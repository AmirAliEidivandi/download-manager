import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import '../domain/source_links.dart';

class ResolvedYoutubeVideo {
  const ResolvedYoutubeVideo({
    required this.title,
    required this.streamUrl,
    required this.totalBytes,
  });

  final String title;
  final Uri streamUrl;
  final int? totalBytes;
}

abstract class YoutubeResolver {
  Future<ResolvedYoutubeVideo> resolve(Uri watchUrl);
}

class ExplodeYoutubeResolver implements YoutubeResolver {
  // one public progressive mp4, no login and no playlist expansion
  @override
  Future<ResolvedYoutubeVideo> resolve(Uri watchUrl) async {
    final videoId = youtubeVideoId(watchUrl.toString());
    if (videoId == null) {
      throw StateError('not a youtube video');
    }
    final client = YoutubeExplode();
    try {
      final video = await client.videos.get(videoId);
      if (video.isLive) {
        throw StateError('live video');
      }
      final manifest = await client.videos.streamsClient.getManifest(video.id);
      final chosen = bestProgressiveMp4([
        for (final stream in manifest.muxed)
          ProgressiveCandidate(
            height: stream.videoResolution.height,
            bitrate: stream.bitrate.bitsPerSecond,
            container: stream.container.name,
            url: stream.url,
            totalBytes: stream.size.totalBytes,
          ),
      ]);
      if (chosen == null) {
        throw StateError('no progressive mp4');
      }
      return ResolvedYoutubeVideo(
        title: video.title,
        streamUrl: chosen.url,
        totalBytes: chosen.totalBytes,
      );
    } finally {
      client.close();
    }
  }
}
