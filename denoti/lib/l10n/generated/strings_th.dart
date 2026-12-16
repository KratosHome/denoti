// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class StringsTh extends Strings {
  StringsTh([String locale = 'th']) : super(locale);

  @override
  String get welcomeTitle => 'อะไรทำให้คุณ\nมีวันที่ดีขึ้น?';

  @override
  String get welcomeBody =>
      'บันทึกอารมณ์และเรื่องราวในแต่ละวัน พอครบสัปดาห์ ลองย้อนดูว่าวันไหนที่คุณรู้สึกดีขึ้น และวันเหล่านั้นมีอะไรเหมือนกันบ้าง';

  @override
  String get localPhone => 'เก็บบันทึกไว้ในโทรศัพท์เท่านั้น';

  @override
  String get localMac => 'เก็บบันทึกไว้ใน Mac เท่านั้น';

  @override
  String get localDetail => 'ใช้ฟรีโดยไม่ต้องลงทะเบียน';

  @override
  String get sync => 'ซิงค์ระหว่างอุปกรณ์';

  @override
  String get syncDetail => 'เร็ว ๆ นี้ · \$5 ต่อเดือน';

  @override
  String get start => 'เริ่มใช้งาน';

  @override
  String get storage => 'การจัดเก็บข้อมูล';

  @override
  String get close => 'ปิด';

  @override
  String get macFree => 'เก็บใน Mac · ฟรี';

  @override
  String get phoneFree => 'เก็บในโทรศัพท์ · ฟรี';

  @override
  String get offline => 'เขียนได้แม้ออฟไลน์ บันทึกจะเก็บไว้ในอุปกรณ์นี้';

  @override
  String get comingPrice => 'เร็ว ๆ นี้ · \$5 ต่อเดือน';

  @override
  String get planDetails =>
      'ต้องสมัครสมาชิกแบบชำระเงินเฉพาะเมื่อต้องการซิงค์บันทึกระหว่างอุปกรณ์';

  @override
  String get goJournal => 'เปิดไดอารี';

  @override
  String get day => 'รายวัน';

  @override
  String get calendar => 'ปฏิทิน';

  @override
  String get stats => 'สถิติ';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get myDay => 'วันของฉัน';

  @override
  String get today => 'วันนี้';

  @override
  String get yesterday => 'เมื่อวาน';

  @override
  String get moodTitle => 'วันนี้เป็นอย่างไรบ้าง?';

  @override
  String get mood1 => 'แย่มาก';

  @override
  String get mood2 => 'แย่';

  @override
  String get mood3 => 'เฉย ๆ';

  @override
  String get mood4 => 'ดี';

  @override
  String get mood5 => 'ดีมาก';

  @override
  String get note => 'โน้ตของฉัน';

  @override
  String get noteHint => 'วันนี้มีอะไรที่น่าจดจำบ้าง?';

  @override
  String get save => 'บันทึก';

  @override
  String get saved => 'บันทึกแล้ว';

  @override
  String get saveError => 'บันทึกไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get readError => 'อ่านบันทึกไม่ได้ ข้อมูลของคุณยังอยู่ในอุปกรณ์นี้';

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get language => 'ภาษา';

  @override
  String get systemLanguage => 'ภาษาของระบบ';

  @override
  String get searchLanguage => 'ค้นหาภาษา';

  @override
  String get noResults => 'ไม่พบภาษา';

  @override
  String get preferences => 'การตั้งค่าแอป';

  @override
  String get localOnly => 'เฉพาะอุปกรณ์นี้';

  @override
  String get monthEmpty => 'เดือนนี้ยังไม่มีบันทึก';

  @override
  String get weekEmpty => 'บันทึกครั้งแรกเพื่อดูสถิติ';

  @override
  String get entries => 'จำนวนบันทึก';

  @override
  String get lastWeek => '7 วันที่ผ่านมา';

  @override
  String get averageMood => 'อารมณ์เฉลี่ย';

  @override
  String get mood => 'อารมณ์';

  @override
  String get notes => 'โน้ต';

  @override
  String get noEntry => 'ไม่มีบันทึกสำหรับวันนี้';

  @override
  String get editDay => 'เปิดในแท็บรายวัน';

  @override
  String get previousMonth => 'เดือนก่อน';

  @override
  String get nextMonth => 'เดือนถัดไป';

  @override
  String get dataInfo => 'ไดอารีของคุณ';

  @override
  String get recentEntries => 'บันทึกล่าสุด';

  @override
  String get back => 'ย้อนกลับ';

  @override
  String get noMood => 'ยังไม่ได้ระบุอารมณ์';

  @override
  String get editLanguage => 'เปลี่ยนภาษา';

  @override
  String get migrationWarning =>
      'นำเข้าบันทึกเก่าบางรายการไม่ได้ ต้นฉบับยังอยู่ในอุปกรณ์นี้';

  @override
  String get done => 'เสร็จสิ้น';
}
