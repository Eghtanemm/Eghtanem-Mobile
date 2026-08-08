import 'package:json_annotation/json_annotation.dart';
import 'video_model.dart';

part 'videos_response.g.dart';

@JsonSerializable()
class VideosResponse {
  final List<Video> data;

  @JsonKey(name: 'current_page')
  final int? currentPage;

  @JsonKey(name: 'last_page')
  final int? lastPage;

  @JsonKey(name: 'per_page')
  final int? perPage;

  final int? total;

  @JsonKey(name: 'next_page_url')
  final String? nextPageUrl;

  VideosResponse({
    required this.data,
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
    this.nextPageUrl,
  });

  /// `next_page_url` is the authoritative signal; the page-number comparison
  /// is the fallback for a response that omits it.
  bool get hasMore =>
      nextPageUrl != null ||
      (currentPage != null && lastPage != null && currentPage! < lastPage!);

  factory VideosResponse.fromJson(Map<String, dynamic> json) =>
      _$VideosResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VideosResponseToJson(this);
}
