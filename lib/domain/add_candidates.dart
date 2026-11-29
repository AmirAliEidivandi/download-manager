import 'download_status.dart';
import 'download_task.dart';
import 'url_parser.dart';

class AddCandidate {
  const AddCandidate({
    required this.url,
    required this.blocked,
    required this.selected,
  });

  final String url;
  final bool blocked;
  final bool selected;
}

class AddSheetModel {
  const AddSheetModel({required this.candidates, required this.nothingFound});

  final List<AddCandidate> candidates;
  final bool nothingFound;
}

AddSheetModel prepareClipboardAdd(String? text, List<DownloadTask> tasks) {
  final urls = _urls(text);
  if (urls.isEmpty) {
    return const AddSheetModel(candidates: [], nothingFound: true);
  }
  return AddSheetModel(
    candidates: [
      for (final url in urls)
        AddCandidate(
          url: url,
          blocked: _blocked(url, tasks),
          selected: !_blocked(url, tasks),
        ),
    ],
    nothingFound: false,
  );
}

bool urlIsBlocked(String url, List<DownloadTask> tasks) => _blocked(url, tasks);

bool _blocked(String url, List<DownloadTask> tasks) {
  return tasks.any(
    (task) => task.url == url && blocksDuplicateUrl(task.status),
  );
}

List<String> _urls(String? text) {
  if (text == null || text.trim().isEmpty) return const [];
  return extractUrls(text);
}
