import 'package:dio/dio.dart';
import 'package:egtanem_application/core/constants/api_endpoints.dart';
import 'package:egtanem_application/features/home/data/models/comment_model.dart';
import 'package:egtanem_application/features/home/data/models/comments_response.dart';
import 'package:egtanem_application/features/home/data/models/like_response.dart';
import 'package:egtanem_application/features/video/data/models/video_model.dart';
import 'package:egtanem_application/features/video/data/models/videos_response.dart';
import 'package:retrofit/retrofit.dart';

part 'video_service.g.dart';

@RestApi(baseUrl: ApiEndpoints.baseUrl)
abstract class VideoService {
  factory VideoService(Dio dio) = _VideoService;

  @GET("/api/videos")
  Future<VideosResponse> getAllVideos({
    @Query("page") int page = 1,
    @Query("per_page") int perPage = 10,
  });

  // Was "/video/{id}/stream" (wrong: singular "video" + returns raw video
  // bytes, not JSON). Single-video metadata lives at the same "/videos/{id}"
  // shape as the rest of this API; the byte stream itself is fetched
  // separately by the cache manager via ApiEndpoints.videoStream.
  @GET("/api/videos/{id}")
  Future<Video> getOneVideo(@Path("id") int id);

  @GET("/api/videos/{id}/comments")
  Future<CommentsResponse> getComments(@Path("id") int videoId);

  @POST("/api/videos/{id}/comments")
  @FormUrlEncoded()
  Future<Comment> addComment(
    @Path("id") int videoId,
    @Field("content") String comment,
  );

  @POST("/api/videos/{id}/toggle-like")
  Future<LikeResponse> likeVideo(@Path("id") int videoId);

  /// Records that the viewer actually watched this video. Deliberately typed
  /// `void` rather than a response model: the client never reads the result
  /// (the feed's view counter comes from the next `/videos` fetch), so this
  /// stays valid whatever shape the endpoint ends up returning.
  @POST("/api/videos/{id}/view")
  Future<void> recordView(@Path("id") int videoId);
}
