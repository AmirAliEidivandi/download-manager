import '../domain/download_status.dart';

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
  static const completed = 'تمام‌شده';
  static const failed = 'ناموفق';
  static const linkHint = 'https://';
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
}

String statusLabel(DownloadStatus status) {
  switch (status) {
    case DownloadStatus.queued:
      return Fa.queued;
    case DownloadStatus.downloading:
      return Fa.downloading;
    case DownloadStatus.paused:
      return 'متوقف';
    case DownloadStatus.completed:
      return Fa.completed;
    case DownloadStatus.failed:
      return Fa.failed;
    case DownloadStatus.canceled:
      return Fa.cancel;
  }
}
