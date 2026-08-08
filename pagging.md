# Paginate the `/videos` feed

## Context

The backend `VideoController@index` already paginates (`$query->paginate($perPage)`, `per_page` accepted 1–100, default 20). The app ignores it: [video_service.dart:17-18](lib/features/video/data/services/video_service.dart#L17-L18) sends no query params, [videos_response.dart](lib/features/video/data/models/videos_response.dart) parses only `data`, and the repo throws the envelope away. So the feed always shows exactly the first 20 videos and there is no way to reach the rest — the vertical `PageView` just dead-ends.

Goal: fetch the feed page-by-page (`per_page=10`) and append the next page as the user swipes toward the end, keeping the existing PageView, refresh, like/comment/view behaviour intact.

### Response shape (confirmed from the controller)

`return response()->json($videos)` serializes a Laravel `LengthAwarePaginator` **flat** — not the `{data, meta, links}` API-Resource wrapper:

```json
{ "current_page": 1, "data": [...], "first_page_url": "...", "from": 1,
  "last_page": 7, "last_page_url": "...", "links": [...],
  "next_page_url": "http://.../videos?page=2", "path": "...",
  "per_page": 10, "prev_page_url": null, "to": 10, "total": 63 }
```

### Two ordering hazards this design must absorb

1. `orderBy('has_seen')` (controller, `$prioritizeUnseen` branch) sorts on data the app *mutates while scrolling* — every `POST /videos/{id}/view` flips a row from unseen to seen. So rows shift between the page-1 and page-2 requests and **page 2 can repeat page-1 videos**. Duplicates would collide on `Key('video_$id')` in the PageView and on the cache-manager key (bare video id, [cache_manager.dart](lib/core/utilities/cache_manager.dart)). → dedupe appended pages by id.
2. When the user has seen everything, the controller *deletes* their `video_views` rows and the feed restarts. That's a server-side wrap-around, not something the client models; `last_page` still bounds us, so no client change needed — just don't assume the feed is stable.

Decisions taken: `per_page=10`; pull-to-refresh resets to page 1 **and** returns the PageView to the first video; only `page` + `per_page` are sent (backend defaults handle `mode`/`sort`/`order`, and the default `seed` is already stable per-user so ranked order is consistent across pages).

---

## Changes

### 1. `lib/features/video/data/models/videos_response.dart`

Add the flat paginator fields (all nullable so a non-paginated response still parses), plus a derived `hasMore`:

```dart
@JsonSerializable()
class VideosResponse {
  final List<Video> data;

  @JsonKey(name: 'current_page') final int? currentPage;
  @JsonKey(name: 'last_page') final int? lastPage;
  @JsonKey(name: 'per_page') final int? perPage;
  final int? total;
  @JsonKey(name: 'next_page_url') final String? nextPageUrl;

  VideosResponse({ required this.data, this.currentPage, this.lastPage,
                   this.perPage, this.total, this.nextPageUrl });

  /// `next_page_url` is the authoritative signal; the page-number comparison
  /// is the fallback for a response that omits it.
  bool get hasMore =>
      nextPageUrl != null ||
      (currentPage != null && lastPage != null && currentPage! < lastPage!);

  factory VideosResponse.fromJson(...) / toJson()   // unchanged
}
```

Ignore `links`, `first_page_url`, `path`, `from`, `to` — unused, and `json_serializable` ignores unknown keys by default.

### 2. `lib/features/video/data/services/video_service.dart`

```dart
@GET("/videos")
Future<VideosResponse> getAllVideos({
  @Query("page") int page = 1,
  @Query("per_page") int perPage = 10,
});
```

First `@Query` in the codebase — nothing else to configure, but `video_service.g.dart` must be regenerated.

### 3. Repository — return the envelope instead of dropping it

- [video_repository.dart:6](lib/features/video/data/repositories/video_repository.dart#L6): `Future<VideosResponse> getAllVideos({int page, int perPage})`
- [video_repository_impl.dart:18-25](lib/features/video/data/repositories/video_repository_impl.dart#L18-L25): pass the args through, return `response` (not `response.data`), keep the existing `on DioException → DioErrorHandler.fromDioException(e)` throw-based pattern used by every other method in this class. Do **not** introduce `Either` here (that's the profile feature's pattern, not this one).

Returning the data-layer `VideosResponse` is consistent with `likeVideo` already returning `LikeResponse`.

### 4. `lib/features/video/presentation/cubit/video_state.dart`

```dart
class VideoLoaded extends VideoState {
  final List<Video> videos;
  final bool hasMore;
  final bool isLoadingMore;
  /// Bumped whenever the feed is *replaced* (initial load / refresh) rather
  /// than appended to. The feed screen watches this to know it must send the
  /// PageView back to the first video; append-only emits leave it alone so
  /// scroll position survives.
  final int feedRevision;

  const VideoLoaded(this.videos, {this.hasMore = false,
    this.isLoadingMore = false, this.feedRevision = 0});

  VideoLoaded copyWith({List<Video>? videos, bool? hasMore, bool? isLoadingMore});

  @override
  List<Object?> get props => [videos, hasMore, isLoadingMore, feedRevision];
}
```

### 5. `lib/features/video/presentation/cubit/video_cubit.dart`

Add private paging state next to the existing `currentPageIndex` field:

```dart
static const int _perPage = 10;
int _page = 1;               // highest page successfully loaded
bool _hasMore = true;
bool _isFetchingPage = false; // in-flight guard, same idea as _likesInFlight
int _feedRevision = 0;
final Set<int> _loadedVideoIds = {};
```

**`loadVideos({focusVideoId})`** — keep the current structure (emit `VideoLoading`, drop id-less videos, prepend the deep-linked video via `getOneVideo` when absent, `VideoError` on failure). Additionally: reset `_page = 1`, `_hasMore = response.hasMore`, clear + repopulate `_loadedVideoIds` (including the prepended focused video, so a later page can't duplicate it), bump `_feedRevision`, and emit `VideoLoaded(videos, hasMore: _hasMore, feedRevision: _feedRevision)`.

**`loadMoreVideos()`** — new:
- Return early unless `state is VideoLoaded`, and if `_isFetchingPage || !_hasMore`.
- Set `_isFetchingPage = true`; emit `loaded.copyWith(isLoadingMore: true)`.
- Fetch `page: _page + 1, perPage: _perPage`; filter `v.id != null`, then drop ids already in `_loadedVideoIds` (hazard 1 above); append the survivors to the *current* state's list — re-read `state as VideoLoaded` after the await, because likes/comments may have mutated it meanwhile.
- On success: `_page++`, `_hasMore = response.hasMore`, add new ids to `_loadedVideoIds`, emit with `isLoadingMore: false` and the **same** `feedRevision`.
- On failure: log via `_logError` and emit `copyWith(isLoadingMore: false)` only — never `VideoError`, which would replace the whole loaded feed with an error screen mid-scroll. Leave `_hasMore` true so the next swipe retries.
- `finally { _isFetchingPage = false; }`
- Edge case: if a page comes back non-empty but *entirely* duplicate while `hasMore` is still true, the list doesn't grow, so the UI's threshold won't re-fire. Guard by continuing to advance `_page` (done above) — the next swipe past the threshold picks up page+1.

**`refreshVideos()`** — keep the no-`VideoLoading` behaviour and the "leave the feed untouched on failure" contract. Reset `_page = 1`, `_hasMore`, `_loadedVideoIds`, set `currentPageIndex = 0`, bump `_feedRevision`, emit the fresh page-1 list.

**`_updateVideo`** ([video_cubit.dart:128-137](lib/features/video/presentation/cubit/video_cubit.dart#L128-L137)) — **must** change from `emit(VideoLoaded(updated))` to `emit(loaded.copyWith(videos: updated))`. Otherwise every like / comment / `setCommentCount` silently resets `hasMore` to `false` and kills pagination.

### 6. `lib/features/home/presentation/screens/navigation_page.dart`

- `ShortsScreen` ([:244-247](lib/features/home/presentation/screens/navigation_page.dart#L244-L247)): pass `hasMore`, `isLoadingMore`, `feedRevision` into `_VideoContent`.
- `_VideoContentState.build` ([:412-421](lib/features/home/presentation/screens/navigation_page.dart#L412-L421)) — in `onPageChanged`, after the existing `updateCurrentPage` + `_preloadNextVideo` calls:

```dart
if (index >= videos.length - 3) {
  context.read<VideoCubit>().loadMoreVideos();
}
```
  (3 videos of lead time; `loadMoreVideos` is idempotent thanks to `_isFetchingPage`, so firing it on every page change near the tail is harmless.)

- Add `didUpdateWidget`: when `widget.feedRevision != oldWidget.feedRevision`, jump back to the first video. `didUpdateWidget` runs before the new `itemCount` is laid out, so do it in a post-frame callback and check `mounted` + `_controller.hasClients`:

```dart
WidgetsBinding.instance.addPostFrameCallback((_) {
  if (mounted && _controller.hasClients) _controller.jumpToPage(0);
});
```
  This also removes a latent crash: without it, refreshing at video #35 leaves the `PageController` on page 35 while `itemCount` drops back to 10.

- Show `isLoadingMore` as a small bottom-centered `CircularProgressIndicator` layered over the `PageView` in a `Stack` — **not** as an extra `itemCount + 1` page, which the user could swipe onto and then have shift under them when the page lands.

No changes needed in [injection.dart](lib/core/utilities/injection.dart) or [app_router.dart:151-162](lib/core/routing/app_router.dart#L151-L162) — `VideoCubit` stays a factory kicked off once with `loadVideos()`.

### 7. Regenerate

```
dart run build_runner build --delete-conflicting-outputs
```
Touches `video_service.g.dart` (new query params) and `videos_response.g.dart` (new fields).

---

## Verification

1. `flutter analyze` clean, then `flutter run`.
2. `PrettyDioLogger` is already wired in [injection.dart](lib/core/utilities/injection.dart) — confirm in the console that the first feed request is `GET /videos?page=1&per_page=10`, and that swiping to video 7–8 fires `GET /videos?page=2&per_page=10`, page 3 after that, and **stops** firing once `next_page_url` is null (compare against `last_page` in the response).
3. Scroll past the first two page boundaries and confirm no video repeats (the dedupe path) and the PageView never jumps or stutters at the seam.
4. Like a video near the tail, then keep swiping — pagination must still trigger (this is the `_updateVideo` / `copyWith` regression to watch for).
5. Pull-to-refresh from the top mid-feed (e.g. at video 25): list collapses to 10 items, PageView lands on the first video, no `PageController` range assertion in the console.
6. Kill the network mid-scroll: the tail-end fetch fails, the feed stays on screen (no full-screen error), and re-enabling the network lets the next swipe load page 2.
7. Deep-link into a video (`focusVideoId`) not on page 1: it appears first, and scrolling through subsequent pages doesn't show it a second time.
8. Log in as a user with fewer than 10 total videos: single page, `hasMore == false`, no extra requests, no loader stuck on screen.
