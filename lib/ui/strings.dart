import '../domain/app_settings.dart';
import '../domain/byte_format.dart';
import '../domain/download_errors.dart';
import '../domain/download_status.dart';
import '../domain/transfer_time.dart';

abstract final class Fa {
  static const appName = 'مدیر دانلود';
  static const add = 'افزودن';
  static const settings = 'تنظیمات';
  static const empty = 'هنوز دانلودی ندارید';
  static const emptyHint = 'لینک را کپی کنید یا بنویسید';
  static const filterEmpty = 'موردی در این فهرست نیست';
  static const addFromClipboard = 'افزودن از کلیپ‌بورد';
  static const linkLabel = 'لینک';
  static const noLink = 'لینکی پیدا نشد';
  static const invalidLink = 'لینک نامعتبر است';
  static const alreadyQueued = 'این لینک در صف است';
  static const pause = 'توقف';
  static const cancel = 'لغو';
  static const resume = 'ادامه';
  static const retry = 'تلاش دوباره';
  static const openFile = 'باز کردن فایل';
  static const showInFolder = 'نمایش در پوشه';
  static const delete = 'حذف';
  static const deleteTitle = 'حذف دانلود';
  static const deleteQuestion = 'فایل هم از حافظه حذف شود؟';
  static const deleteRowOnly = 'فقط ردیف';
  static const deleteFile = 'حذف فایل';
  static const dismiss = 'انصراف';
  static const missingFile = 'فایل پیدا نشد';
  static const saveFolder = 'محل ذخیره';
  static const changeFolder = 'تغییر';
  static const concurrency = 'دانلود هم‌زمان';
  static const connectionsPerFile = 'اتصال هر فایل';
  static const show = 'نمایش';
  static const quit = 'خروج';
  static const all = 'همه';
  static const downloading = 'در حال دانلود';
  static const queued = 'در انتظار';
  static const paused = 'متوقف';
  static const completed = 'تمام‌شده';
  static const failed = 'ناموفق';
  static const linkHint = 'https:// یا magnet:';
  static const speedLimit = 'محدودیت سرعت';
  static const speedUnlimited = '۰ یعنی نامحدود';
  static const speedUnit = 'کیلوبایت بر ثانیه';
  static const language = 'زبان';
  static const persian = 'فارسی';
  static const english = 'English';
  static const categories = 'دسته‌ها';
  static const category = 'دسته';
  static const addCategory = 'افزودن دسته';
  static const rename = 'تغییر نام';
  static const categoryName = 'نام دسته';
  static const deleteCategory = 'حذف دسته';
  static const allCategories = 'همه دسته‌ها';
  static const categoryExists = 'این دسته وجود دارد';
  static const reorder = 'جابه‌جایی';
  static const clipboardHistory = 'تاریخچه کلیپ‌بورد';
  static const clipboardHistoryOff =
      'تاریخچه کلیپ‌بورد خاموش است. آن را در تنظیمات ویندوز روشن کنید.';
  static const clipboardHistoryFailed = 'خواندن تاریخچه کلیپ‌بورد ممکن نشد.';
  static const browserReceive = 'دریافت از مرورگر';
  static const browserReceiveHint =
      'افزونهٔ مرورگر لینک را به این برنامه می‌فرستد. همان رمز را در افزونه ذخیره کنید.';
  static const browserAddress = '127.0.0.1:17841';
  static const browserToken = 'رمز ارتباط';
  static const copyToken = 'کپی رمز';
  static const tokenCopied = 'رمز کپی شد';
  static const browserPortBusy = 'ارتباط مرورگر باز نشد.';
  static const nearbyDevices = 'دستگاه‌های نزدیک';
  static const discoverable = 'شناسایی در شبکه محلی';
  static const discoverableHint = 'فقط لینک به صف دستگاه دیگر فرستاده می‌شود';
  static const pairingCodeLabel = 'کد اتصال';
  static const otherDeviceCode = 'کد دستگاه دیگر';
  static const pairAction = 'اتصال';
  static const noPairedDevices = 'هنوز دستگاهی متصل نشده';
  static const viewQueue = 'مشاهده صف';
  static const sendToQueue = 'فرستادن به صف';
  static const deviceUnreachable = 'دستگاه در دسترس نیست';
  static const noLan = 'شبکه محلی پیدا نشد';
  static const pairFailed = 'اتصال برقرار نشد';
  static const pairNotFound = 'دستگاهی با این کد پیدا نشد';
  static const codeInvalid = 'کد باید شش رقم باشد';
  static const sentToQueue = 'به صف دستگاه اضافه شد';
  static const listenFailed = 'شنیدن روی شبکه ممکن نشد';
  static const remoteEmpty = 'صف این دستگاه خالی است';
  static const refresh = 'تازه‌سازی';
  static const torrentFile = 'فایل تورنت';
  static const estimating = 'در حال محاسبه';
  static const percentWord = 'درصد';
  static const transferQueue = 'صف انتقال';
  static const columnName = 'نام فایل';
  static const columnStatus = 'وضعیت';
  static const columnProgress = 'پیشرفت';
  static const columnSize = 'حجم';
  static const columnSpeed = 'سرعت';
  static const columnTime = 'زمان';
  static const columnAction = 'عمل';
}

abstract final class En {
  static const appName = 'Download Manager';
  static const add = 'Add';
  static const settings = 'Settings';
  static const empty = 'No downloads yet';
  static const emptyHint = 'Paste or type a link';
  static const filterEmpty = 'Nothing in this list';
  static const addFromClipboard = 'Add from clipboard';
  static const linkLabel = 'Link';
  static const noLink = 'No link found';
  static const invalidLink = 'The link is invalid';
  static const alreadyQueued = 'This link is already queued';
  static const pause = 'Pause';
  static const cancel = 'Cancel';
  static const resume = 'Resume';
  static const retry = 'Retry';
  static const openFile = 'Open file';
  static const showInFolder = 'Show in folder';
  static const delete = 'Delete';
  static const deleteTitle = 'Delete download';
  static const deleteQuestion = 'Also delete the file from storage?';
  static const deleteRowOnly = 'Row only';
  static const deleteFile = 'Delete file';
  static const dismiss = 'Dismiss';
  static const missingFile = 'File not found';
  static const saveFolder = 'Save location';
  static const changeFolder = 'Change';
  static const concurrency = 'Simultaneous downloads';
  static const connectionsPerFile = 'Connections per file';
  static const show = 'Show';
  static const quit = 'Quit';
  static const all = 'All';
  static const downloading = 'Downloading';
  static const queued = 'Queued';
  static const paused = 'Paused';
  static const completed = 'Completed';
  static const failed = 'Failed';
  static const linkHint = 'https:// or magnet:';
  static const torrentFile = 'Torrent file';
  static const speedLimit = 'Speed limit';
  static const speedUnlimited = '0 means unlimited';
  static const speedUnit = 'KB/s';
  static const language = 'Language';
  static const persian = 'فارسی';
  static const english = 'English';
  static const categories = 'Categories';
  static const category = 'Category';
  static const addCategory = 'Add category';
  static const rename = 'Rename';
  static const categoryName = 'Category name';
  static const deleteCategory = 'Delete category';
  static const allCategories = 'All categories';
  static const categoryExists = 'That category already exists';
  static const reorder = 'Reorder';
  static const clipboardHistory = 'Clipboard history';
  static const clipboardHistoryOff =
      'Clipboard history is off. Turn it on in Windows settings.';
  static const clipboardHistoryFailed = 'Clipboard history could not be read.';
  static const browserReceive = 'Receive from browser';
  static const browserReceiveHint =
      'The browser extension sends links to this app. Save the same token in the extension.';
  static const browserAddress = '127.0.0.1:17841';
  static const browserToken = 'Connection token';
  static const copyToken = 'Copy token';
  static const tokenCopied = 'Token copied';
  static const browserPortBusy = 'The browser connection could not be opened.';
  static const nearbyDevices = 'Nearby devices';
  static const discoverable = 'Discoverable on the local network';
  static const discoverableHint =
      'Only a link is sent to the other device’s queue';
  static const pairingCodeLabel = 'Pairing code';
  static const otherDeviceCode = 'Other device’s code';
  static const pairAction = 'Pair';
  static const noPairedDevices = 'No paired devices yet';
  static const viewQueue = 'View queue';
  static const sendToQueue = 'Send to queue';
  static const deviceUnreachable = 'The device is unreachable';
  static const noLan = 'No local network found';
  static const pairFailed = 'Pairing failed';
  static const pairNotFound = 'No device with that code was found';
  static const codeInvalid = 'The code must be six digits';
  static const sentToQueue = 'Added to the device queue';
  static const listenFailed = 'Listening on the network failed';
  static const remoteEmpty = 'This device’s queue is empty';
  static const refresh = 'Refresh';
  static const estimating = 'Estimating';
  static const percentWord = 'percent';
  static const transferQueue = 'Transfer queue';
  static const columnName = 'File';
  static const columnStatus = 'Status';
  static const columnProgress = 'Progress';
  static const columnSize = 'Size';
  static const columnSpeed = 'Speed';
  static const columnTime = 'Time';
  static const columnAction = 'Action';
}

class AppCopy {
  const AppCopy(this.language);

  final AppLanguage language;

  bool get isPersian => language != AppLanguage.en;

  String get appName => isPersian ? Fa.appName : En.appName;
  String get add => isPersian ? Fa.add : En.add;
  String get settings => isPersian ? Fa.settings : En.settings;
  String get empty => isPersian ? Fa.empty : En.empty;
  String get emptyHint => isPersian ? Fa.emptyHint : En.emptyHint;
  String get filterEmpty => isPersian ? Fa.filterEmpty : En.filterEmpty;
  String get addFromClipboard =>
      isPersian ? Fa.addFromClipboard : En.addFromClipboard;
  String get linkLabel => isPersian ? Fa.linkLabel : En.linkLabel;
  String get noLink => isPersian ? Fa.noLink : En.noLink;
  String get invalidLink => isPersian ? Fa.invalidLink : En.invalidLink;
  String get alreadyQueued => isPersian ? Fa.alreadyQueued : En.alreadyQueued;
  String get pause => isPersian ? Fa.pause : En.pause;
  String get cancel => isPersian ? Fa.cancel : En.cancel;
  String get resume => isPersian ? Fa.resume : En.resume;
  String get retry => isPersian ? Fa.retry : En.retry;
  String get openFile => isPersian ? Fa.openFile : En.openFile;
  String get showInFolder => isPersian ? Fa.showInFolder : En.showInFolder;
  String get delete => isPersian ? Fa.delete : En.delete;
  String get deleteTitle => isPersian ? Fa.deleteTitle : En.deleteTitle;
  String get deleteQuestion =>
      isPersian ? Fa.deleteQuestion : En.deleteQuestion;
  String get deleteRowOnly => isPersian ? Fa.deleteRowOnly : En.deleteRowOnly;
  String get deleteFile => isPersian ? Fa.deleteFile : En.deleteFile;
  String get dismiss => isPersian ? Fa.dismiss : En.dismiss;
  String get missingFile => isPersian ? Fa.missingFile : En.missingFile;
  String get saveFolder => isPersian ? Fa.saveFolder : En.saveFolder;
  String get changeFolder => isPersian ? Fa.changeFolder : En.changeFolder;
  String get concurrency => isPersian ? Fa.concurrency : En.concurrency;
  String get connectionsPerFile =>
      isPersian ? Fa.connectionsPerFile : En.connectionsPerFile;
  String get show => isPersian ? Fa.show : En.show;
  String get quit => isPersian ? Fa.quit : En.quit;
  String get all => isPersian ? Fa.all : En.all;
  String get downloading => isPersian ? Fa.downloading : En.downloading;
  String get queued => isPersian ? Fa.queued : En.queued;
  String get paused => isPersian ? Fa.paused : En.paused;
  String get completed => isPersian ? Fa.completed : En.completed;
  String get failed => isPersian ? Fa.failed : En.failed;
  String get linkHint => isPersian ? Fa.linkHint : En.linkHint;
  String get speedLimit => isPersian ? Fa.speedLimit : En.speedLimit;
  String get speedUnlimited =>
      isPersian ? Fa.speedUnlimited : En.speedUnlimited;
  String get speedUnit => isPersian ? Fa.speedUnit : En.speedUnit;
  String get languageLabel => isPersian ? Fa.language : En.language;
  String get persian => isPersian ? Fa.persian : En.persian;
  String get english => isPersian ? Fa.english : En.english;
  String get categories => isPersian ? Fa.categories : En.categories;
  String get category => isPersian ? Fa.category : En.category;
  String get addCategory => isPersian ? Fa.addCategory : En.addCategory;
  String get rename => isPersian ? Fa.rename : En.rename;
  String get categoryName => isPersian ? Fa.categoryName : En.categoryName;
  String get deleteCategory =>
      isPersian ? Fa.deleteCategory : En.deleteCategory;
  String get allCategories => isPersian ? Fa.allCategories : En.allCategories;
  String get categoryExists =>
      isPersian ? Fa.categoryExists : En.categoryExists;
  String get reorder => isPersian ? Fa.reorder : En.reorder;
  String get clipboardHistory =>
      isPersian ? Fa.clipboardHistory : En.clipboardHistory;
  String get clipboardHistoryOff =>
      isPersian ? Fa.clipboardHistoryOff : En.clipboardHistoryOff;
  String get clipboardHistoryFailed =>
      isPersian ? Fa.clipboardHistoryFailed : En.clipboardHistoryFailed;
  String get browserReceive =>
      isPersian ? Fa.browserReceive : En.browserReceive;
  String get browserReceiveHint =>
      isPersian ? Fa.browserReceiveHint : En.browserReceiveHint;
  String get browserAddress =>
      isPersian ? Fa.browserAddress : En.browserAddress;
  String get browserToken => isPersian ? Fa.browserToken : En.browserToken;
  String get copyToken => isPersian ? Fa.copyToken : En.copyToken;
  String get tokenCopied => isPersian ? Fa.tokenCopied : En.tokenCopied;
  String get browserPortBusy =>
      isPersian ? Fa.browserPortBusy : En.browserPortBusy;
  String get nearbyDevices => isPersian ? Fa.nearbyDevices : En.nearbyDevices;
  String get discoverable => isPersian ? Fa.discoverable : En.discoverable;
  String get discoverableHint =>
      isPersian ? Fa.discoverableHint : En.discoverableHint;
  String get pairingCodeLabel =>
      isPersian ? Fa.pairingCodeLabel : En.pairingCodeLabel;
  String get otherDeviceCode =>
      isPersian ? Fa.otherDeviceCode : En.otherDeviceCode;
  String get pairAction => isPersian ? Fa.pairAction : En.pairAction;
  String get noPairedDevices =>
      isPersian ? Fa.noPairedDevices : En.noPairedDevices;
  String get viewQueue => isPersian ? Fa.viewQueue : En.viewQueue;
  String get sendToQueue => isPersian ? Fa.sendToQueue : En.sendToQueue;
  String get deviceUnreachable =>
      isPersian ? Fa.deviceUnreachable : En.deviceUnreachable;
  String get noLan => isPersian ? Fa.noLan : En.noLan;
  String get pairFailed => isPersian ? Fa.pairFailed : En.pairFailed;
  String get pairNotFound => isPersian ? Fa.pairNotFound : En.pairNotFound;
  String get codeInvalid => isPersian ? Fa.codeInvalid : En.codeInvalid;
  String get sentToQueue => isPersian ? Fa.sentToQueue : En.sentToQueue;
  String get listenFailed => isPersian ? Fa.listenFailed : En.listenFailed;
  String get remoteEmpty => isPersian ? Fa.remoteEmpty : En.remoteEmpty;
  String get refresh => isPersian ? Fa.refresh : En.refresh;
  String get torrentFile => isPersian ? Fa.torrentFile : En.torrentFile;
  String get estimating => isPersian ? Fa.estimating : En.estimating;
  String get percentWord => isPersian ? Fa.percentWord : En.percentWord;
  String get transferQueue => isPersian ? Fa.transferQueue : En.transferQueue;
  String get columnName => isPersian ? Fa.columnName : En.columnName;
  String get columnStatus => isPersian ? Fa.columnStatus : En.columnStatus;
  String get columnProgress =>
      isPersian ? Fa.columnProgress : En.columnProgress;
  String get columnSize => isPersian ? Fa.columnSize : En.columnSize;
  String get columnSpeed => isPersian ? Fa.columnSpeed : En.columnSpeed;
  String get columnTime => isPersian ? Fa.columnTime : En.columnTime;
  String get columnAction => isPersian ? Fa.columnAction : En.columnAction;

  String digits(String value) => isPersian ? toPersianDigits(value) : value;

  String remainingLine(Duration? remaining) {
    if (remaining == null) return estimating;
    final length = formatDuration(remaining, persian: isPersian);
    if (isPersian) return 'مانده $length';
    return '$length left';
  }

  String finishedLine(DateTime completedAt, Duration took) {
    final clock = formatClock(completedAt, persian: isPersian);
    final length = formatDuration(took, persian: isPersian);
    if (isPersian) return 'تمام‌شده $clock · $length';
    return 'Completed $clock · $length';
  }

  String percent(int value) => '${digits('$value')}${isPersian ? '٪' : '%'}';

  String movedToCategory(String name) {
    if (isPersian) return 'دانلودهای این دسته به «$name» منتقل می‌شوند؟';
    return 'Downloads in this category move to "$name".';
  }

  String errorText(String? message) {
    if (message == null || message.isEmpty) return '';
    if (isPersian) return message;
    return switch (message) {
      DownloadErrors.notFound => 'File not found',
      DownloadErrors.forbidden => 'Access was denied',
      DownloadErrors.network => 'Network error',
      DownloadErrors.diskFull => 'The disk is full',
      DownloadErrors.failed => 'The download failed',
      DownloadErrors.storagePermission => 'Storage permission was denied',
      DownloadErrors.youtube => 'This video cannot be downloaded',
      DownloadErrors.torrent => 'The torrent failed',
      DownloadErrors.torrentFolder =>
        'The save folder cannot be used for a torrent',
      DownloadErrors.invalidTorrent => 'The torrent file is invalid',
      DownloadErrors.torrentUnsupported =>
        'Torrents are not available on Android',
      Fa.alreadyQueued => alreadyQueued,
      _ => message,
    };
  }

  String statusText(DownloadStatus status) {
    switch (status) {
      case DownloadStatus.queued:
        return queued;
      case DownloadStatus.downloading:
        return downloading;
      case DownloadStatus.paused:
        return paused;
      case DownloadStatus.completed:
        return completed;
      case DownloadStatus.failed:
        return failed;
      case DownloadStatus.canceled:
        return cancel;
    }
  }
}

String statusLabel(DownloadStatus status, [AppCopy? copy]) {
  return (copy ?? const AppCopy(AppLanguage.fa)).statusText(status);
}
