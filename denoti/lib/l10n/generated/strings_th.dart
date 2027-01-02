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
  String get welcomeJournal => 'อารมณ์และบันทึก';

  @override
  String get welcomeJournalDetail =>
      'แยกให้คะแนนงาน การออกกำลังกาย และความสัมพันธ์';

  @override
  String get welcomePlans => 'แผนที่ทำซ้ำ';

  @override
  String get welcomePlansDetail => 'งาน รายการเตือน และนาฬิกาปลุก';

  @override
  String get welcomeStats => 'สถิติและปฏิทิน';

  @override
  String get welcomeStatsDetail => 'ดูว่าวันไหนคุณอารมณ์ดีขึ้น';

  @override
  String get localPhone => 'เก็บบันทึกไว้ในโทรศัพท์เท่านั้น';

  @override
  String get localMac => 'เก็บบันทึกไว้ใน Mac เท่านั้น';

  @override
  String get localDetail => 'ใช้ฟรี ไม่ต้องลงทะเบียน';

  @override
  String get sync => 'ซิงค์ระหว่างอุปกรณ์';

  @override
  String get syncDetail => 'เร็ว ๆ นี้ · \$5 ต่อเดือน';

  @override
  String get syncPrivacy =>
      'เซิร์ฟเวอร์เก็บการเปลี่ยนแปลงที่เข้ารหัสไว้จนกว่าจะส่งถึงปลายทาง สูงสุด 30 วัน';

  @override
  String get syncOnlineOnly =>
      'อุปกรณ์ทั้งสองเครื่องต้องออนไลน์พร้อมกัน การเปลี่ยนแปลงจะอยู่ในเครื่องที่แก้ไขจนกว่าอีกเครื่องจะยืนยันว่าได้รับแล้ว';

  @override
  String get syncConsentRequired =>
      'ต้องขอความยินยอมอีกครั้งเพื่อส่งการเปลี่ยนแปลงภายหลัง';

  @override
  String get syncQueueConsent => 'เปิดการจัดส่งภายหลัง';

  @override
  String get syncQueueTerms =>
      'เมื่อเปิด Denoti คุณจะได้รับการเปลี่ยนแปลงโดยอัตโนมัติ แม้อีกอุปกรณ์จะออฟไลน์อยู่ การซิงค์ใช้การเข้ารหัสจากต้นทางถึงปลายทาง เมื่อปิดการซิงค์ การรับส่งข้อมูลจะหยุดลง เซิร์ฟเวอร์จะลบการเปลี่ยนแปลงที่ได้รับแล้วเมื่ออุปกรณ์ปลายทางยืนยันว่าบันทึกแล้ว หรืออย่างช้าภายใน 30 วัน';

  @override
  String get authTitle => 'บัญชี';

  @override
  String get authLocal => 'โหมดในเครื่อง';

  @override
  String get authLocalInfo =>
      'เมื่อเข้าสู่ระบบ Denoti จะซิงค์ประวัติ การแก้ไข และการลบโดยอัตโนมัติเฉพาะหมวดที่เลือกไว้บนอุปกรณ์ทั้งสองเครื่องในบัญชีเดียวกัน หากเปิดหมวดที่เกี่ยวข้อง ระบบจะซิงค์ค่าตัวนับรายวันและการเชื่อมโยงงานกับ “ความสัมพันธ์” ด้วย';

  @override
  String get authUnavailable => 'เวอร์ชันนี้ยังไม่ได้ตั้งค่าการลงชื่อเข้าใช้';

  @override
  String get authSignIn => 'ลงชื่อเข้าใช้โดยไม่ต้องใช้รหัสผ่าน Denoti';

  @override
  String get authEnter => 'ลงชื่อเข้าใช้ Denoti';

  @override
  String authContinueWith(String provider) {
    return 'ลงชื่อเข้าใช้ด้วย $provider';
  }

  @override
  String get authConnected => 'ลงชื่อเข้าใช้แล้ว';

  @override
  String get authMethods => 'วิธีลงชื่อเข้าใช้';

  @override
  String get authCode => 'รหัสแบบใช้ครั้งเดียว';

  @override
  String get authCodeHint =>
      'คัดลอกรหัส 12 ตัวอักษรจากหน้า Denoti ในเบราว์เซอร์แล้ววางที่นี่ภายใน 2 นาที';

  @override
  String get authCodeInvalid =>
      'รหัสไม่ถูกต้องหรือหมดอายุแล้ว โปรดเริ่มลงชื่อเข้าใช้ใหม่';

  @override
  String get authLink => 'เพิ่มวิธีลงชื่อเข้าใช้';

  @override
  String get authConfirmLink =>
      'เพิ่มวิธีลงชื่อเข้าใช้นี้ในโปรไฟล์ปัจจุบันไหม ใช้เฉพาะบัญชีของคุณเองเท่านั้น';

  @override
  String get authConflict =>
      'วิธีลงชื่อเข้าใช้นี้เชื่อมกับโปรไฟล์อื่นอยู่หรือเพิ่มไว้แล้ว';

  @override
  String get authError => 'ลงชื่อเข้าใช้ไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get authSignOut => 'ออกจากระบบ';

  @override
  String get authSessionEnded => 'เซสชันสิ้นสุดแล้ว โปรดลงชื่อเข้าใช้อีกครั้ง';

  @override
  String get authSignOutError =>
      'สิ้นสุดเซสชันบนเซิร์ฟเวอร์ไม่ได้ โปรดตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get trustTitle => 'อุปกรณ์ที่เชื่อถือได้';

  @override
  String get trustStart => 'ลองเชื่อมต่ออีกครั้ง';

  @override
  String get trustHere => 'อุปกรณ์นี้';

  @override
  String get trustReady => 'เชื่อถือแล้ว';

  @override
  String get trustRefresh => 'รีเฟรชรายการ';

  @override
  String get trustRevoke => 'เพิกถอนสิทธิ์เข้าถึง';

  @override
  String get trustRevokeHint =>
      'อุปกรณ์นั้นจะออกจากระบบ แต่บันทึกในเครื่องจะยังอยู่ หากต้องการเชื่อมต่ออีกครั้ง ให้เข้าสู่ระบบบนอุปกรณ์นั้นอีกครั้ง';

  @override
  String get trustReset => 'เปลี่ยนคีย์อุปกรณ์';

  @override
  String get trustResetHint =>
      'ระบบจะลบคีย์ปัจจุบันและสิ้นสุดเซสชัน ลงชื่อเข้าใช้อีกครั้งเพื่อสร้างคีย์ใหม่';

  @override
  String get trustDelete => 'ลบโปรไฟล์';

  @override
  String get trustDeleteHint =>
      'ระบบจะลบโปรไฟล์ วิธีลงชื่อเข้าใช้ และเซสชันบนอุปกรณ์ทุกเครื่องอย่างถาวร บันทึกในเครื่องจะยังคงอยู่';

  @override
  String get trustError =>
      'ยืนยันสิทธิ์เข้าถึงไม่ได้ โปรดรีเฟรชรายการแล้วลองอีกครั้ง';

  @override
  String get trustUnlock => 'อนุญาตให้เข้าถึงพวงกุญแจ';

  @override
  String get trustUnlockHint =>
      'หากต้องการคืนค่าการเข้าสู่ระบบ ให้อนุญาตให้ Denoti อ่านเซสชันที่บันทึกไว้ในพวงกุญแจ macOS ป้อนรหัสผ่านในหน้าต่างของระบบเท่านั้น';

  @override
  String get syncAwaitingPair =>
      'เข้าสู่ระบบด้วยบัญชีเดียวกันบนอุปกรณ์อื่น ระบบจะเริ่มซิงค์โดยอัตโนมัติ';

  @override
  String get syncUpdateDevice => 'อัปเดตและเปิด Denoti บนอุปกรณ์อื่น';

  @override
  String get trustVaultError =>
      'พื้นที่จัดเก็บข้อมูลที่ปลอดภัยไม่พร้อมใช้งาน โปรดปลดล็อกอุปกรณ์แล้วลองอีกครั้ง';

  @override
  String get trustSignOutHint =>
      'การออกจากระบบจะลบคีย์ของอุปกรณ์นี้ บันทึกในเครื่องจะยังคงอยู่';

  @override
  String get syncConflicts => 'การเปลี่ยนแปลงที่ขัดแย้งกัน';

  @override
  String get syncConflictHint =>
      'เลือกเวอร์ชันที่ต้องการเก็บไว้ ช่องอื่นจะไม่เปลี่ยนแปลง';

  @override
  String get syncNoConflicts => 'แก้ไขข้อขัดแย้งทั้งหมดแล้ว';

  @override
  String get syncQueue => 'รอการส่งมอบ';

  @override
  String get syncToSend => 'รอส่ง';

  @override
  String get syncOnServer => 'บนเซิร์ฟเวอร์';

  @override
  String get syncNeedsChoice => 'ต้องเลือก';

  @override
  String get syncCompare => 'เปรียบเทียบเวอร์ชัน';

  @override
  String get syncDecideLater => 'ตัดสินใจภายหลัง';

  @override
  String get syncOtherDevice => 'อุปกรณ์อื่น';

  @override
  String get syncMergeManually => 'รวมด้วยตนเอง';

  @override
  String get syncKeepBoth => 'เก็บทั้งสองเวอร์ชัน';

  @override
  String get syncPreview => 'ตัวอย่าง';

  @override
  String get syncOriginal => 'ต้นฉบับ';

  @override
  String get syncCopy => 'สำเนา';

  @override
  String get syncLinks => 'การเชื่อมโยง';

  @override
  String get syncNoLinks => 'ไม่มีการเชื่อมโยง';

  @override
  String get syncChoose => 'เก็บเวอร์ชันนี้ไว้';

  @override
  String get syncRemoved => 'ลบบันทึก';

  @override
  String get syncKeep => 'เก็บบันทึกไว้';

  @override
  String get syncCleared => 'ล้างข้อมูลในช่อง';

  @override
  String get syncLocalVersion => 'บนอุปกรณ์นี้';

  @override
  String get syncStale =>
      'บันทึกมีการเปลี่ยนแปลง โปรดตรวจสอบแต่ละเวอร์ชันอีกครั้ง';

  @override
  String get syncAreaName => 'ชื่อด้าน';

  @override
  String get syncAreaIcon => 'ไอคอนประจำด้าน';

  @override
  String get syncAreaQuestion => 'คำถามประจำด้าน';

  @override
  String get syncCounterValue => 'ค่าตัวนับรายวัน';

  @override
  String get syncRelationshipLink => 'การเชื่อมโยงงานกับ “ความสัมพันธ์”';

  @override
  String get syncEntry => 'บันทึก';

  @override
  String get syncQueueHint =>
      'การเปลี่ยนแปลงจะรออยู่ในคิวของอุปกรณ์นี้จนกว่าอุปกรณ์ปลายทางทุกเครื่องจะยืนยันว่าบันทึกแล้ว หากเปิดการจัดส่งภายหลัง เซิร์ฟเวอร์จะเก็บการเปลี่ยนแปลงที่เข้ารหัสไว้สูงสุด 30 วัน';

  @override
  String get syncStart => 'เปิดการซิงค์';

  @override
  String get syncScope =>
      'อุปกรณ์ที่ยืนยันแล้วจะซิงค์ประวัติที่บันทึกไว้ รายการใหม่ การแก้ไข และการลบเฉพาะหมวดที่เปิดไว้ทั้งสองเครื่อง ซึ่งอาจรวมถึงการตั้งค่าและค่ารายวันของตัวนับ รวมถึงการเชื่อมโยงงานกับ “ความสัมพันธ์”';

  @override
  String get syncCategories => 'หมวดที่ซิงค์';

  @override
  String get syncCategoriesHint =>
      'ตัวเลือกนี้ใช้กับอุปกรณ์เครื่องนี้ ระบบจะซิงค์ประวัติที่บันทึกไว้ รายการใหม่ การแก้ไข และการลบเฉพาะหมวดที่เปิดไว้ทั้งสองเครื่อง เมื่อปิดหมวดใด หมวดที่ต้องใช้หมวดนั้นจะปิดไปด้วย ข้อมูลในเครื่องยังคงอยู่ เปิดการซิงค์ไฟล์แนบแยกต่างหาก';

  @override
  String syncRequires(String categories) {
    return 'เปิด $categories ก่อน';
  }

  @override
  String get syncCatDay => 'อารมณ์และข้อความประจำวัน';

  @override
  String get syncCatAreas => 'หมวดหมู่ ช่องกรอกข้อมูล และลำดับ';

  @override
  String get syncCatEntries => 'บันทึกและคะแนนของหมวดหมู่';

  @override
  String get syncCatPlans => 'งาน การทำซ้ำ และงานย่อย';

  @override
  String get syncCatNotes => 'โน้ตและลิงก์';

  @override
  String get syncCatTimers => 'ตัวจับเวลา';

  @override
  String get syncCatGoals => 'เป้าหมายและรางวัล';

  @override
  String get syncCatReminders => 'รายการเตือนและคำเตือน';

  @override
  String get syncCatAlarms => 'นาฬิกาปลุก';

  @override
  String get syncCatCounter => 'ตัวนับและค่ารายวัน';

  @override
  String get syncCatRelationships => 'การเชื่อมโยงงานกับ “ความสัมพันธ์”';

  @override
  String get syncCatRules => 'กฎจำกัดเวลาใช้แอป';

  @override
  String get syncCatPreferences => 'ภาษา ธีม และการ์ดสถิติ';

  @override
  String get syncAttachments => 'โน้ตเสียงและภาพวาด';

  @override
  String get syncAttachmentsHint =>
      'เปิดแยกกันบนอุปกรณ์ทั้งสองเครื่องที่รองรับ';

  @override
  String get syncAttachmentsConsent =>
      'อุปกรณ์ที่ยืนยันแล้วจะซิงค์โน้ตเสียงและภาพวาดของทุกวันที่บันทึกไว้ รวมถึงวันก่อนหน้า การแก้ไข และการลบ แบบร่างและไฟล์ที่ใหญ่กว่า 5 MiB จะอยู่ในเครื่องนี้เท่านั้น การปิดตัวเลือกนี้จะไม่ลบสำเนาที่บันทึกไว้';

  @override
  String get syncAttachmentsLarge => 'ไฟล์ในเครื่องที่ใหญ่กว่า 5 MiB';

  @override
  String get syncAttachmentKeep => 'เก็บไฟล์แนบไว้';

  @override
  String get syncExcluded =>
      'โน้ตและรายการอื่นในหมวดหมู่ “ความสัมพันธ์” ข้อมูลรอบเดือน แบบร่าง ข้อมูลสุขภาพ และการตั้งค่าความปลอดภัยจะอยู่ในอุปกรณ์นี้เท่านั้น โน้ตเสียงและภาพวาดต้องได้รับความยินยอมแยกต่างหาก';

  @override
  String get syncWaiting => 'กำลังรอซิงค์';

  @override
  String get syncSending => 'กำลังส่งการเปลี่ยนแปลง…';

  @override
  String get syncOnline => 'เชื่อมต่อแล้ว';

  @override
  String get syncRetrying => 'จะลองอีกครั้งโดยอัตโนมัติ';

  @override
  String get syncLastExchange => 'ซิงค์สำเร็จครั้งล่าสุด';

  @override
  String get syncNever => 'ยังไม่เคยซิงค์';

  @override
  String get syncQueued => 'ในจำนวนนี้อยู่บนเซิร์ฟเวอร์';

  @override
  String get syncExpires => 'วันหมดอายุที่ใกล้ที่สุด';

  @override
  String get syncNoPackets => 'คิวว่าง';

  @override
  String get syncRecovering => 'กำลังตรวจสอบอีกครั้ง';

  @override
  String get syncFailed => 'ซิงค์ไม่สำเร็จ';

  @override
  String get syncConnectionError =>
      'ตรวจสอบการเชื่อมต่ออินเทอร์เน็ตและดูว่าเข้าถึงเซิร์ฟเวอร์ได้หรือไม่';

  @override
  String get syncLocalError => 'เตรียมการเปลี่ยนแปลงบนอุปกรณ์นี้ไม่สำเร็จ';

  @override
  String get syncNow => 'ซิงค์ตอนนี้';

  @override
  String get syncServerMissing =>
      'แอปเวอร์ชันนี้ยังไม่ได้ตั้งค่าเซิร์ฟเวอร์ซิงค์';

  @override
  String get syncNeedsPeer => 'กำลังรออุปกรณ์อื่น';

  @override
  String get syncWaitingDelivery => 'กำลังรอการยืนยันว่าได้รับแล้ว';

  @override
  String get syncReconcileHint =>
      'ครบกำหนดเก็บข้อมูลแล้ว Denoti จะส่งการเปลี่ยนแปลงล่าสุดอีกครั้ง';

  @override
  String get supportTitle => 'ฝ่ายช่วยเหลือ';

  @override
  String get supportWrite => 'ติดต่อเรา';

  @override
  String get supportIntro =>
      'ทีม Denoti จะได้รับข้อความของคุณในแชตส่วนตัวบน Telegram';

  @override
  String get supportTopic => 'หัวข้อ';

  @override
  String get supportBug => 'ข้อผิดพลาด';

  @override
  String get supportIdea => 'ไอเดีย';

  @override
  String get supportQuestion => 'คำถาม';

  @override
  String get supportMessage => 'ข้อความ';

  @override
  String get supportHint => 'เกิดอะไรขึ้น หรืออยากให้เราปรับปรุงอะไร';

  @override
  String get supportContact => 'ช่องทางรับคำตอบ';

  @override
  String get supportContactHint => 'อีเมลหรือ @username';

  @override
  String get supportNoContact => 'หากไม่มีข้อมูลติดต่อ เราจะตอบกลับไม่ได้';

  @override
  String get supportInvalidContact =>
      'กรอกอีเมลที่ถูกต้องหรือชื่อผู้ใช้ Telegram ในรูปแบบ @username';

  @override
  String get supportDevice => 'แนบแพลตฟอร์มและเวอร์ชันแอป';

  @override
  String get supportPrivacyTitle => 'ข้อมูลที่ส่ง';

  @override
  String get supportScreenshotAdd => 'เพิ่มภาพหน้าจอ';

  @override
  String get supportScreenshot => 'ภาพหน้าจอ';

  @override
  String get supportScreenshotPreview => 'ดูภาพหน้าจอ';

  @override
  String get supportScreenshotRemove => 'นำภาพหน้าจอออก';

  @override
  String get supportScreenshotError => 'เปิดรูปภาพนี้ไม่ได้ โปรดเลือกรูปอื่น';

  @override
  String supportScreenshotLimit(int limit) {
    return 'ข้อความที่แนบภาพหน้าจอมีได้ไม่เกิน $limit ตัวอักษร โปรดย่อข้อความหรือนำภาพหน้าจอออก';
  }

  @override
  String get supportPrivacy =>
      'ระบบจะแนบเฉพาะภาพหน้าจอที่คุณเลือก โปรดซ่อนรหัสผ่านและรหัสเข้าใช้ ระบบจะไม่แนบรายการบันทึกประจำวันหรือบันทึกข้อผิดพลาดโดยอัตโนมัติ';

  @override
  String get supportSend => 'ส่ง';

  @override
  String get supportSending => 'กำลังส่ง…';

  @override
  String get supportSent => 'ข้อความถึงทีมงานแล้ว';

  @override
  String get supportThanks => 'ขอบคุณที่ช่วยเราปรับปรุง Denoti!';

  @override
  String get supportNew => 'ข้อความใหม่';

  @override
  String get supportOffline => 'ไม่มีการเชื่อมต่อ';

  @override
  String get supportDraftSaved => 'บันทึกฉบับร่างไว้ในอุปกรณ์นี้แล้ว';

  @override
  String get supportDraftError => 'บันทึกฉบับร่างในอุปกรณ์นี้ไม่ได้';

  @override
  String get supportUnknown => 'รอการยืนยัน';

  @override
  String get supportUnknownDetail =>
      'ยังไม่ทราบว่าข้อความถึงทีมงานหรือไม่ โปรดตรวจสอบสถานะเพื่อป้องกันการส่งซ้ำ';

  @override
  String get supportCheck => 'ตรวจสอบสถานะ';

  @override
  String get supportLimited => 'คำขอมากเกินไป โปรดลองใหม่ในอีกหนึ่งนาที';

  @override
  String get supportDailyLimit =>
      'เครือข่ายนี้ส่งคำขอได้สูงสุด 5 รายการใน 24 ชั่วโมง โปรดลองอีกครั้งภายหลัง';

  @override
  String get supportUnavailable => 'ส่งไม่ได้ โปรดลองอีกครั้งภายหลัง';

  @override
  String get supportInvalid => 'ตรวจสอบข้อความและข้อมูลติดต่อ';

  @override
  String get supportRetry => 'ส่งอีกครั้ง';

  @override
  String get supportNumber => 'หมายเลขคำขอ';

  @override
  String get supportReply => 'เราจะตอบกลับผ่านช่องทางที่คุณระบุ';

  @override
  String get supportTeam => 'ทีม Denoti';

  @override
  String get supportExplain =>
      'เล่าปัญหาหรือเสนอไอเดียได้โดยไม่ต้องสมัครสมาชิก';

  @override
  String get supportRequired => 'จำเป็น';

  @override
  String get supportSyncTitle => 'หากไม่เห็นการเปลี่ยนแปลง';

  @override
  String get supportSyncOnline =>
      'เชื่อมต่ออินเทอร์เน็ตและเปิด Denoti บนอุปกรณ์ทั้งสองเครื่อง';

  @override
  String get supportSyncAccount =>
      'ตรวจสอบว่าเลือกโปรไฟล์ Denoti เดียวกันบนอุปกรณ์ทั้งสองเครื่อง';

  @override
  String get supportSyncTrust =>
      'ตรวจสอบว่าอุปกรณ์ทั้งสองเครื่องได้รับความเชื่อถือและเปิดซิงค์ข้อมูลที่ต้องการแล้ว';

  @override
  String get supportMine => 'คำขอของฉัน';

  @override
  String get supportNotProvided => 'ไม่ได้ระบุ';

  @override
  String get supportCheckInfo => 'การตรวจสอบสถานะจะไม่สร้างคำขอใหม่';

  @override
  String get supportChecking => 'กำลังตรวจสอบ…';

  @override
  String get analyticsTitle => 'การวิเคราะห์ทางเทคนิค';

  @override
  String get analyticsLocal => 'Denoti คำนวณสถิติของบันทึกบนอุปกรณ์นี้';

  @override
  String get analyticsReport =>
      'หากคุณยินยอม เซิร์ฟเวอร์ซิงค์ของ Denoti จะได้รับเฉพาะเวอร์ชันแอป แพลตฟอร์ม และประเภทผลการซิงค์ รายงานไม่มีเนื้อหาบันทึกหรือรหัสระบุตัวตน';

  @override
  String get analyticsRetention =>
      'เซิร์ฟเวอร์เก็บเฉพาะยอดรวมในหน่วยความจำและรีเซ็ตเป็นศูนย์ทุกวันเวลา 00:00 UTC';

  @override
  String get analyticsToggle => 'ส่งรายงานทางเทคนิค';

  @override
  String get analyticsChoice =>
      'คุณปิดรายงานที่นี่ได้ทุกเมื่อ การซิงค์จะยังทำงานต่อไป';

  @override
  String get analyticsUnavailable =>
      'ยังไม่ได้ตั้งค่าเซิร์ฟเวอร์ซิงค์ในรุ่นนี้ จึงไม่มีการส่งรายงาน';

  @override
  String get planColor => 'สีของงาน';

  @override
  String get colorAuto => 'อัตโนมัติ';

  @override
  String get colorAccent => 'สีเน้น';

  @override
  String get colorLavender => 'ลาเวนเดอร์';

  @override
  String get colorBlue => 'ฟ้า';

  @override
  String get colorMint => 'มิ้นต์';

  @override
  String get colorGold => 'ทอง';

  @override
  String get colorPink => 'ชมพู';

  @override
  String get backupTitle => 'ข้อมูลสำรองที่เข้ารหัส';

  @override
  String get backupAutomatic => 'สำรองข้อมูลอัตโนมัติ';

  @override
  String get backupAutomaticHint =>
      'Denoti จะบันทึกข้อมูลสำรองแยกไว้ในอุปกรณ์นี้ 5 นาทีหลังจากการเปลี่ยนแปลงล่าสุด';

  @override
  String get backupAutomaticUnlock =>
      'สร้างหรือตรวจสอบข้อมูลสำรองด้วยตนเองเพื่อให้ Denoti บันทึกกุญแจไว้ในพวงกุญแจของอุปกรณ์นี้';

  @override
  String get backupAutomaticActive =>
      'การสำรองข้อมูลจะดำเนินต่อโดยอัตโนมัติเมื่อปลดล็อกหรือเปิดแอปใหม่';

  @override
  String get backupAutomaticKeyError =>
      'เข้าถึงกุญแจสำรองข้อมูลในพวงกุญแจไม่ได้ โปรดตรวจสอบข้อมูลสำรองที่สร้างด้วยตนเองอีกครั้ง';

  @override
  String get backupAutomaticKeyRemovalError =>
      'ปิดการสำรองข้อมูลอัตโนมัติแล้ว ปลดล็อคพวงกุญแจเพื่อลบกุญแจที่บันทึกไว้';

  @override
  String get backupAutomaticKeyPending => 'กำลังตรวจสอบพวงกุญแจ…';

  @override
  String get backupAutomaticFailed => 'อัปเดตข้อมูลสำรองอัตโนมัติไม่ได้';

  @override
  String get backupAutomaticExport => 'บันทึกข้อมูลสำรองอัตโนมัติ…';

  @override
  String get backupAutomaticLatest => 'ข้อมูลสำรองล่าสุดบนอุปกรณ์นี้';

  @override
  String get backupFolderLatest => 'บันทึกลงโฟลเดอร์ล่าสุด';

  @override
  String get backupTimeUnknown => 'ยังไม่มีข้อมูล';

  @override
  String get backupFolder => 'โฟลเดอร์สำรองข้อมูลเพิ่มเติม';

  @override
  String get backupFolderHint =>
      'Denoti จะเก็บข้อมูลสำรองที่เข้ารหัส 7 ชุดล่าสุดจากอุปกรณ์นี้ไว้ในโฟลเดอร์ที่เลือกบนอุปกรณ์หรือใน iCloud Drive';

  @override
  String get backupFolderChoose => 'เลือกโฟลเดอร์…';

  @override
  String get backupFolderChange => 'เปลี่ยนโฟลเดอร์…';

  @override
  String get backupFolderRemove => 'หยุดใช้โฟลเดอร์นี้';

  @override
  String get backupFolderError =>
      'ใช้โฟลเดอร์นี้ไม่ได้ ตรวจสอบสิทธิ์หรือเลือกโฟลเดอร์อื่น';

  @override
  String get backupFolderWriteError =>
      'สำเนาในเครื่องปลอดภัย แต่บันทึกสำเนาเพิ่มเติมไม่ได้';

  @override
  String get backupFolderLocal => 'เฉพาะบนอุปกรณ์นี้';

  @override
  String get backupAutomaticReadError => 'โหลดการตั้งค่านี้ไม่ได้';

  @override
  String get backupAutomaticError => 'บันทึกการตั้งค่าไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get backupIntro =>
      'ข้อมูลสำรองประกอบด้วยบันทึกประจำวัน โน้ตเสียง และภาพวาด คุณสร้างและตรวจสอบข้อมูลสำรองได้โดยไม่ต้องลงชื่อเข้าใช้';

  @override
  String get backupPasswordHint =>
      'ใช้รหัสผ่านแยกต่างหากที่มีอย่างน้อย 12 ตัวอักษร เก็บรหัสผ่านไว้ในที่ปลอดภัย เพราะ Denoti ไม่สามารถกู้คืนรหัสผ่านให้ได้';

  @override
  String get backupCreate => 'สร้างและตรวจสอบ';

  @override
  String get backupReplace => 'แทนที่ข้อมูลสำรอง';

  @override
  String get backupReplacePrompt =>
      'ต้องการแทนที่ข้อมูลสำรองเดิมหลังจากตรวจสอบข้อมูลสำรองใหม่สำเร็จแล้วไหม';

  @override
  String get backupVerify => 'ตรวจสอบการกู้คืน';

  @override
  String get backupSuccess =>
      'ตรวจสอบแล้วว่ากู้คืนได้ บันทึกในไดอารีไม่มีการเปลี่ยนแปลง';

  @override
  String get backupCreateError =>
      'สร้างและตรวจสอบข้อมูลสำรองไม่ได้ โปรดตรวจสอบพื้นที่ว่างแล้วลองอีกครั้ง';

  @override
  String get backupVerifyError =>
      'โปรดตรวจสอบรหัสผ่าน ข้อมูลสำรองอาจเสียหายหรือไม่พร้อมใช้งาน';

  @override
  String get backupReadError => 'ตรวจสอบไม่ได้ว่ามีข้อมูลสำรองอยู่หรือไม่';

  @override
  String get backupTooLarge =>
      'ไดอารีมีขนาดใหญ่เกินกว่าจะสำรองข้อมูลบนอุปกรณ์นี้ได้';

  @override
  String get backupExport => 'บันทึกไฟล์…';

  @override
  String get backupExportHint =>
      'ไฟล์จะมีข้อมูล ณ เวลาที่สำรองไว้ คุณต้องใช้รหัสผ่านของข้อมูลสำรองชุดนั้นเพื่อเปิดไฟล์';

  @override
  String get backupExportSuccess => 'บันทึกไฟล์ที่เข้ารหัสแล้ว';

  @override
  String get backupExportError =>
      'บันทึกไฟล์ไม่ได้ ตรวจสอบพื้นที่ว่างหรือเลือกโฟลเดอร์อื่น';

  @override
  String get backupExportStale =>
      'ข้อมูลสำรองในอุปกรณ์นี้มีการเปลี่ยนแปลงหรือไม่พร้อมใช้งาน โปรดรีเฟรชแล้วลองอีกครั้ง';

  @override
  String get backupImport => 'กู้คืนจากไฟล์…';

  @override
  String get backupImportHint =>
      'ป้อนรหัสผ่านของข้อมูลสำรองที่เลือกเพื่อตรวจสอบโดยไม่เปลี่ยนแปลงบันทึกประจำวัน';

  @override
  String get backupImportCheck => 'ตรวจสอบไฟล์';

  @override
  String get backupImportPreview => 'ตัวอย่าง';

  @override
  String get backupImportDate => 'วันที่แก้ไขไฟล์';

  @override
  String get backupImportAttachments => 'ไฟล์แนบ';

  @override
  String get backupImportWarning =>
      'การกู้คืนจะแทนที่บันทึกประจำวันปัจจุบันด้วยข้อมูลจากข้อมูลสำรอง การเปลี่ยนแปลงที่ไม่ได้อยู่ในข้อมูลสำรองจะสูญหาย';

  @override
  String get backupImportReadError =>
      'เปิดไฟล์ไม่ได้ โปรดเลือกไฟล์สำรองรูปแบบ .denoti ที่คุณเข้าถึงได้';

  @override
  String get backupImportIncompatible =>
      'Denoti เวอร์ชันนี้ไม่รองรับรูปแบบหรือโครงสร้างข้อมูลของข้อมูลสำรองนี้';

  @override
  String get backupImportTooLarge =>
      'ไฟล์มีขนาดเกินขีดจำกัดที่อนุญาตสำหรับข้อมูลสำรอง';

  @override
  String get backupRestore => 'กู้คืนบันทึกประจำวัน…';

  @override
  String get backupRestoreConfirm => 'แทนที่บันทึกประจำวัน';

  @override
  String get backupRestoreHint =>
      'ป้อนรหัสผ่านของข้อมูลสำรองนี้อีกครั้งเพื่อยืนยันการแทนที่ ระบบจะปิดการซิงค์บนอุปกรณ์นี้ หากเกิดข้อผิดพลาด ข้อมูลปัจจุบันจะยังอยู่ครบ';

  @override
  String get backupRestoreProgress => 'กำลังกู้คืนบันทึกประจำวัน…';

  @override
  String get backupRestoreSuccess =>
      'กู้คืนบันทึกประจำวันแล้ว การซิงค์บนอุปกรณ์นี้ปิดอยู่';

  @override
  String get backupRestoreError =>
      'กู้คืนบันทึกประจำวันไม่สำเร็จ ข้อมูลปัจจุบันยังอยู่ครบ';

  @override
  String get backupRestorePasswordError =>
      'รหัสผ่านของข้อมูลสำรองไม่ถูกต้อง โปรดลองอีกครั้ง';

  @override
  String get backupRestoreWarning =>
      'ระบบจะนำการเปลี่ยนแปลงที่ยังไม่ได้ส่งออกจากคิว บันทึกที่กู้คืนจะอยู่ในอุปกรณ์นี้เท่านั้นจนกว่าคุณจะเปิดการซิงค์อีกครั้ง';

  @override
  String get backupRestoreAlarms => 'ระบบจะหยุดนาฬิกาปลุกที่กู้คืนไว้ชั่วคราว';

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
  String get plans => 'แผน';

  @override
  String get tasks => 'งาน';

  @override
  String get reminders => 'รายการเตือน';

  @override
  String get alarms => 'นาฬิกาปลุก';

  @override
  String get alarm => 'นาฬิกาปลุก';

  @override
  String get alarmAdd => 'เพิ่มเวลาปลุก';

  @override
  String get alarmNew => 'เวลาปลุกใหม่';

  @override
  String get alarmEdit => 'แก้ไขเวลาปลุก';

  @override
  String get alarmDelete => 'ลบเวลาปลุก';

  @override
  String get alarmRemoveHint =>
      'ระบบจะลบเวลาปลุกนี้และยกเลิกการปลุกซ้ำที่เลื่อนไว้';

  @override
  String get alarmName => 'ชื่อเวลาปลุก';

  @override
  String get alarmWake => 'ตื่นนอน';

  @override
  String get alarmNext => 'ปลุกครั้งถัดไป';

  @override
  String get alarmEmpty => 'ยังไม่ได้ตั้งปลุก';

  @override
  String get alarmNoNext => 'ไม่มีกำหนดปลุก';

  @override
  String get alarmSnooze => 'เลื่อนปลุก 10 นาที';

  @override
  String get alarmStop => 'หยุด';

  @override
  String get alarmSnoozed => 'เลื่อนปลุกแล้ว';

  @override
  String get alarmRinging => 'ถึงเวลาแล้ว';

  @override
  String get alarmTest => 'ทดสอบเสียง';

  @override
  String get alarmPermission => 'อนุญาตให้ตั้งปลุก';

  @override
  String get alarmDenied =>
      'การตั้งปลุกถูกปิดไว้ในการตั้งค่าระบบ บันทึกตารางเวลาแล้ว';

  @override
  String get alarmFallback =>
      'อุปกรณ์นี้รองรับเฉพาะรายการเตือนทั่วไป เสียงขึ้นอยู่กับการตั้งค่าการแจ้งเตือนและโหมดโฟกัส';

  @override
  String get alarmLimit =>
      'ตั้งปลุกบางรายการไม่ได้ ปิดเวลาปลุกที่ไม่ใช้หรือลดช่วงเวลาที่ตั้งไว้';

  @override
  String get alarmPast => 'เลือกเวลาในอนาคตหรือเปลี่ยนการตั้งค่าการปลุกซ้ำ';

  @override
  String get alarmDevice => 'อุปกรณ์ที่ปลุก';

  @override
  String get alarmDeviceHint =>
      'เปิด Denoti บนอุปกรณ์ที่เลือกเพื่อรับกำหนดการและอนุญาตให้ตั้งปลุก';

  @override
  String get alarmSignal => 'เวลาปลุก';

  @override
  String get alarmEnabled => 'เปิด';

  @override
  String get alarmDisabled => 'ปิด';

  @override
  String get alarmUnavailable =>
      'ตั้งปลุกไม่ได้ โปรดตรวจสอบสิทธิ์แล้วลองอีกครั้ง';

  @override
  String get alarmHorizon =>
      'สำหรับตารางเวลาที่ซับซ้อน Denoti จะตั้งปลุกล่วงหน้าไว้จำนวนหนึ่ง เปิดแอปเป็นระยะเพื่อตั้งปลุกครั้งต่อไป';

  @override
  String get alarmUsage =>
      'Denoti ใช้นาฬิกาปลุกเพื่อเตือนคุณตามเวลาที่เลือกแม้ในขณะที่หน้าจอล็อกอยู่';

  @override
  String get alarmPreview => 'ดูตัวอย่าง';

  @override
  String get alarmCancelSnooze => 'ยกเลิกการเลื่อนปลุก';

  @override
  String get alarmCheck => 'ดูตัวอย่างการปลุก';

  @override
  String get alarmMacNotice =>
      'Mac ใช้การแจ้งเตือน เสียงขึ้นอยู่กับการตั้งค่าการแจ้งเตือนและโหมดโฟกัส หาก Mac อยู่ในโหมดพักเครื่อง เสียงอาจไม่ดัง';

  @override
  String get alarmHaptics => 'การสั่น';

  @override
  String get alarmHapticsSystem => 'ควบคุมโดย iOS';

  @override
  String get alarmTrial => 'การปลุกทดสอบ';

  @override
  String get alarmTrialAction => 'ตั้งเวลาทดสอบการปลุก';

  @override
  String get alarmTrialHint =>
      'บันทึกเพื่อตั้งปลุกจริงหนึ่งครั้ง เสียงปลุกอาจดังแม้เปิดโหมดปิดเสียง';

  @override
  String get alarmTrialFallback =>
      'บันทึกเพื่อตั้งเวลาส่งการแจ้งเตือนทดสอบหนึ่งครั้ง';

  @override
  String get alarmSoundFallback =>
      'เสียงนี้ไม่พร้อมใช้งาน ระบบจะใช้เสียงของระบบแทน';

  @override
  String get newReminder => 'รายการเตือนใหม่';

  @override
  String get editReminder => 'แก้ไขรายการเตือน';

  @override
  String get addReminder => 'เพิ่มรายการเตือน';

  @override
  String get createReminder => 'สร้างรายการเตือน';

  @override
  String get deleteReminder => 'ลบรายการเตือน';

  @override
  String get deleteReminderHint =>
      'ระบบจะลบรายการเตือนนี้และการแจ้งเตือนทั้งหมดที่ตั้งไว้สำหรับรายการนี้';

  @override
  String get reminderText => 'ข้อความเตือน';

  @override
  String get reminderPlaceholder => 'เช่น รดน้ำต้นไม้';

  @override
  String get reminderTimes => 'เวลาแจ้งเตือน';

  @override
  String get reminderTimeHint =>
      'ตั้งได้สูงสุดวันละ 3 ครั้ง การแจ้งเตือนแต่ละครั้งจะนับแยกกัน';

  @override
  String get addTime => 'เพิ่มเวลา';

  @override
  String get removeTime => 'ลบเวลา';

  @override
  String get duplicateTime => 'เลือกเวลานี้ไว้แล้ว';

  @override
  String get noReminderTimes =>
      'เลยเวลาแจ้งเตือนทั้งหมดแล้ว โปรดเปลี่ยนเวลาหรือวันที่';

  @override
  String get activeReminders => 'เปิดใช้งาน';

  @override
  String get taskReminders => 'รายการเตือนงาน';

  @override
  String get noReminders => 'ยังไม่มีรายการเตือน';

  @override
  String get noRemindersHint => 'เลือกวันและเวลาที่ต้องการรับการแจ้งเตือน';

  @override
  String get pauseReminder => 'หยุดชั่วคราว';

  @override
  String get resumeReminder => 'ทำต่อ';

  @override
  String get paused => 'หยุดชั่วคราวอยู่';

  @override
  String get active => 'เปิดใช้งาน';

  @override
  String get ended => 'สิ้นสุดแล้ว';

  @override
  String get nextAlert => 'การแจ้งเตือนครั้งถัดไป';

  @override
  String get alertSound => 'เสียง';

  @override
  String get alertSounds => 'เสียงแจ้งเตือน';

  @override
  String get alerts => 'การแจ้งเตือน';

  @override
  String get alertOff => 'ไม่แจ้งเตือน';

  @override
  String get alertAtStart => 'เมื่อเริ่ม';

  @override
  String get alertBefore => 'ก่อนเริ่ม';

  @override
  String get alertDenied =>
      'ปิดการแจ้งเตือนอยู่ โปรดอนุญาตการแจ้งเตือนในการตั้งค่าระบบ';

  @override
  String get alertFailed => 'อัปเดตการแจ้งเตือนไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get enableAlerts => 'เปิดการแจ้งเตือน';

  @override
  String get alertEnabled => 'อนุญาตการแจ้งเตือนแล้ว';

  @override
  String get alertHorizon =>
      'Denoti ตั้งเวลาแจ้งเตือนล่วงหน้าได้สูงสุด 60 ครั้ง เปิดแอปเพื่ออัปเดตตารางเวลา';

  @override
  String get soundSystem => 'เสียงระบบ';

  @override
  String get soundSilent => 'ปิดเสียง';

  @override
  String get soundInherit => 'ค่าเริ่มต้น';

  @override
  String get soundDew => 'หยดน้ำ';

  @override
  String get soundOrbit => 'ทำนองนุ่มนวล';

  @override
  String get soundChime => 'กระดิ่ง';

  @override
  String get soundTide => 'น้ำขึ้น';

  @override
  String get soundAdd => 'นำเข้าเสียง';

  @override
  String get soundBuiltIn => 'เสียงในแอป';

  @override
  String get soundCustom => 'เสียงของฉัน';

  @override
  String get soundPreview => 'ฟังตัวอย่าง';

  @override
  String get soundRemove => 'ลบเสียง';

  @override
  String get soundRemoveHint => 'รายการที่ใช้เสียงนี้จะกลับไปใช้ค่าเริ่มต้น';

  @override
  String get soundInvalid => 'เปิดเสียงนี้ไม่ได้ โปรดเลือกไฟล์เสียงอื่น';

  @override
  String get soundLimit => 'เลือกไฟล์เสียงที่สั้นกว่า 30 วินาที';

  @override
  String get soundGroups => 'ประเภทการแจ้งเตือน';

  @override
  String get soundAreaHint =>
      'เสียงที่เลือกให้แต่ละด้านจะใช้แทนเสียงกลุ่ม คุณยังเลือกเสียงเฉพาะสำหรับรายการเตือนแต่ละรายการได้ด้วย';

  @override
  String get soundImportHint =>
      'เสียงต้องสั้นกว่า 30 วินาที ไฟล์จะเก็บไว้ในอุปกรณ์นี้';

  @override
  String get reminderLabel => 'รายการเตือน';

  @override
  String get planAdd => 'เพิ่มงาน';

  @override
  String get planNew => 'งานใหม่';

  @override
  String get planCreate => 'สร้างงาน';

  @override
  String get planNameHint => 'เช่น เดินเล่นริมแม่น้ำ';

  @override
  String get planEdit => 'แก้ไขงาน';

  @override
  String get planRemove => 'ลบงาน';

  @override
  String get planRemoveConfirm => 'ลบงานนี้ไหม?';

  @override
  String get planOnlyThis => 'เฉพาะครั้งนี้';

  @override
  String get planFollowing => 'ครั้งนี้และครั้งถัดไปทั้งหมด';

  @override
  String get planOnce => 'ครั้งเดียว';

  @override
  String get planDaily => 'ทุกวัน';

  @override
  String get planWeekly => 'เลือกวัน';

  @override
  String get planWeekdays => 'วันจันทร์ถึงศุกร์';

  @override
  String get planRepeat => 'ทำซ้ำ';

  @override
  String get planChooseDays => 'เลือกอย่างน้อยหนึ่งวันในสัปดาห์';

  @override
  String get planNoArea => 'ไม่ระบุด้าน';

  @override
  String get planDate => 'วันที่';

  @override
  String get planTime => 'เวลา';

  @override
  String get planPending => 'วางแผนไว้';

  @override
  String get planCompleted => 'เสร็จแล้ว';

  @override
  String get planEmpty => 'ไม่มีงานในวันที่เลือก';

  @override
  String get planNext => 'ทำซ้ำครั้งถัดไป';

  @override
  String get planPrevWeek => 'สัปดาห์ก่อน';

  @override
  String get planNextWeek => 'สัปดาห์ถัดไป';

  @override
  String get planError => 'บันทึกการเปลี่ยนแปลงไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get planUndo => 'ทำเครื่องหมายว่ายังไม่เสร็จ';

  @override
  String get planCheck => 'ทำเครื่องหมายว่าเสร็จแล้ว';

  @override
  String get planAllDone => 'ทำงานเสร็จครบทุกงานแล้ว';

  @override
  String get planOnceHint => 'เมื่อทำเสร็จแล้ว งานนี้จะไม่เกิดซ้ำ';

  @override
  String get planDailyHint => 'งานนี้จะแสดงทุกวัน';

  @override
  String get planScope => 'ต้องการเปลี่ยนแปลงครั้งไหนบ้าง?';

  @override
  String get planSeriesHint => 'งานในวันก่อนหน้าจะไม่เปลี่ยนแปลง';

  @override
  String get repeatNone => 'ไม่ทำซ้ำ';

  @override
  String get repeatWeekends => 'วันเสาร์และอาทิตย์';

  @override
  String get repeatWeekly => 'ทุกสัปดาห์';

  @override
  String get repeatMonthly => 'ทุกเดือน';

  @override
  String get repeatYearly => 'ทุกปี';

  @override
  String get repeatCustom => 'กำหนดตารางเอง';

  @override
  String get repeatCustomHint => 'ช่วงเวลา วันในสัปดาห์ หรือวันที่ในเดือน';

  @override
  String get repeatApply => 'ใช้';

  @override
  String get repeatEnd => 'สิ้นสุด';

  @override
  String get repeatNever => 'ไม่สิ้นสุด';

  @override
  String get repeatUnlimited => 'ไม่กำหนดวันสิ้นสุด';

  @override
  String get repeatUntil => 'ตามวันที่กำหนด';

  @override
  String get repeatCount => 'ตามจำนวนครั้ง';

  @override
  String get repeatCountHint => 'การทำซ้ำแต่ละครั้งจะนับแยกกัน';

  @override
  String get repeatInclusive => 'รวมวันที่นี้ด้วย';

  @override
  String get repeatEndTitle => 'หยุดทำซ้ำเมื่อใด';

  @override
  String get repeatDays => 'วัน';

  @override
  String get repeatWeeks => 'สัปดาห์';

  @override
  String get repeatMonths => 'เดือน';

  @override
  String get repeatYears => 'ปี';

  @override
  String get repeatDayUnit => 'วัน';

  @override
  String get repeatWeekUnit => 'สัปดาห์';

  @override
  String get repeatMonthUnit => 'เดือน';

  @override
  String get repeatYearUnit => 'ปี';

  @override
  String get repeatEvery => 'ทำซ้ำทุก';

  @override
  String get repeatOnDays => 'วันในสัปดาห์';

  @override
  String get repeatByDate => 'ตามวันที่';

  @override
  String get repeatByWeekday => 'ตามวันในสัปดาห์';

  @override
  String get repeatOrdinal => 'สัปดาห์ของเดือน';

  @override
  String get repeatFirst => 'แรก';

  @override
  String get repeatSecond => 'ที่สอง';

  @override
  String get repeatThird => 'ที่สาม';

  @override
  String get repeatFourth => 'ที่สี่';

  @override
  String get repeatLast => 'สุดท้าย';

  @override
  String get repeatDayOfMonth => 'วันที่ในเดือน';

  @override
  String get repeatSchedule => 'ตารางเวลา';

  @override
  String get repeatNoDates =>
      'ไม่มีวันที่ตรงกับตารางนี้ โปรดเปลี่ยนเงื่อนไขการทำซ้ำหรือวันสิ้นสุด';

  @override
  String get repeatMonday => 'สัปดาห์เริ่มวันจันทร์';

  @override
  String get repeatUpcoming => 'วันที่ถัดไป';

  @override
  String get repeatShortMonth =>
      'หากเดือนใดไม่มีวันที่เลือก งานจะตรงกับวันสุดท้ายของเดือนนั้น โดยครั้งถัดไปจะยังยึดวันที่เลือกไว้เดิม';

  @override
  String repeatEveryDays(String value) {
    return 'ทุก $value วัน';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'ทุก $value สัปดาห์';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'ทุก $value เดือน';
  }

  @override
  String repeatEveryYears(String value) {
    return 'ทุก $value ปี';
  }

  @override
  String repeatOnDate(String value) {
    return 'วันที่ $value';
  }

  @override
  String repeatUpTo(String value) {
    return 'ถึง $value รวมวันนั้นด้วย';
  }

  @override
  String repeatAfter(String value) {
    return 'หลังจาก $value ครั้ง';
  }

  @override
  String get stats => 'สถิติ';

  @override
  String get apps => 'แอป';

  @override
  String get usageDevices => 'แยกตามอุปกรณ์';

  @override
  String get usagePhone => 'โทรศัพท์';

  @override
  String get usageComputer => 'คอมพิวเตอร์';

  @override
  String get usageSum => 'เวลารวมทุกอุปกรณ์';

  @override
  String get usageSumHint =>
      'หากใช้หลายอุปกรณ์พร้อมกัน ระบบจะนับเวลาแยกกัน ขีดจำกัดมีผลกับแต่ละอุปกรณ์แยกกัน';

  @override
  String get usageShare => 'แชร์เวลารวมรายวัน';

  @override
  String get usageShareHint =>
      'แชร์เฉพาะเวลารวมรายวันและประเภทอุปกรณ์ โดยไม่แชร์ชื่อแอป เมื่อปิดการแชร์ ระบบจะลบยอดรวมในการซิงค์ครั้งถัดไป';

  @override
  String get usageManual => 'กรอกเวลารวมของวัน';

  @override
  String get usageManualSource => 'กรอกเอง';

  @override
  String get usageAppleHint =>
      'Apple แสดงเวลาหน้าจอในรายงานของระบบเท่านั้น หากต้องการดูเวลาใช้งาน iPhone บนคอมพิวเตอร์ ให้กรอกเวลารวมของวันด้วยตนเอง';

  @override
  String get usageWaiting => 'เปิดการแชร์เวลารวมรายวันบนอุปกรณ์ทั้งสองเครื่อง';

  @override
  String get usageNoSource => 'อุปกรณ์นี้ยังไม่ได้ส่งข้อมูลสำหรับช่วงเวลานี้';

  @override
  String get usageUpdated => 'อัปเดตเมื่อ';

  @override
  String get usageInvalid => 'ระบุระยะเวลาตั้งแต่ 0 ถึง 24 ชั่วโมง';

  @override
  String get usageNotConnected =>
      'หากต้องการแชร์เวลารวม ให้เปิดการซิงค์ Denoti บนอุปกรณ์ทั้งสองเครื่อง';

  @override
  String get usageUpgrade =>
      'เซิร์ฟเวอร์และอุปกรณ์ทั้งสองเครื่องต้องรองรับการแชร์เวลารวม';

  @override
  String get usagePartial => 'นับเฉพาะวันที่มีข้อมูล';

  @override
  String get usageClear => 'ลบเวลารวมของวัน';

  @override
  String get usageDeviceLocal => 'อุปกรณ์นี้';

  @override
  String get usageAutomatic => 'อัตโนมัติ';

  @override
  String get usageOff => 'ปิดการติดตามเวลาอยู่';

  @override
  String get appTimeTitle => 'เวลาใช้งานแอป';

  @override
  String get appTimeEmpty => 'ยังไม่มีข้อมูลในช่วงเวลานี้';

  @override
  String get appTimeUnavailable =>
      'เวอร์ชันนี้ยังไม่รองรับการบันทึกเวลาอัตโนมัติ';

  @override
  String get appTimePermission => 'อนุญาตให้บันทึกเวลาหรือไม่';

  @override
  String get appTimeConsent =>
      'อนุญาตให้ Denoti เข้าถึงเวลาหน้าจอ คุณสามารถถอนสิทธิ์ได้ในการตั้งค่าระบบ';

  @override
  String get appTimeAndroidConsent =>
      'ไปที่การตั้งค่า Android แล้วอนุญาตให้ Denoti เข้าถึงสถิติการใช้งาน ข้อมูลของแต่ละแอปจะอยู่ในอุปกรณ์นี้เท่านั้น ระบบจะแชร์เวลารวมรายวันเมื่อคุณอนุญาตเท่านั้น';

  @override
  String get appTimeAndroidSettings => 'เปิดการตั้งค่า';

  @override
  String get appTimeAndroidAlerts =>
      'คุณยังใช้แอปได้ตามปกติ Android อาจส่งการแจ้งเตือนล่าช้า';

  @override
  String get appTimeAndroidTask =>
      'รายงานรวมเวลาทั้งหมดที่ใช้ในแอป ตัวจับเวลาของงานทำงานแยกกัน';

  @override
  String get appTimeAllow => 'อนุญาตให้เข้าถึง';

  @override
  String get appTimeDenied =>
      'การเข้าถึงเวลาหน้าจอปิดอยู่ โปรดตรวจสอบการตั้งค่าระบบ';

  @override
  String get appTimeCheck => 'ตรวจสอบสิทธิ์';

  @override
  String get appTimeAppleGuide =>
      'ในการตั้งค่า ให้เปิดเวลาหน้าจอแล้วเปิดกิจกรรมบนแอปและเว็บไซต์ ระบบจะบันทึกเวลาแม้ปิด Denoti อยู่';

  @override
  String get appTimePrivacy => 'Denoti ไม่อ่านเนื้อหาบนหน้าจอ';

  @override
  String get appTimeTracking => 'ติดตามเวลา';

  @override
  String get appTimeTrackingHint =>
      'เมื่อเปิดใช้ฟีเจอร์นี้ Denoti จะบันทึกเวลาที่คุณใช้ในแอปที่กำลังใช้งานอยู่ขณะที่ Denoti ทำงาน ข้อมูลของแต่ละแอปจะอยู่ในอุปกรณ์นี้เท่านั้น ระบบจะแชร์เวลารวมรายวันเมื่อคุณอนุญาตเท่านั้น';

  @override
  String get appTimeDesktopHint =>
      'ขณะที่ Denoti ทำงาน ระบบจะบันทึกเวลาที่คุณใช้ในแอปที่กำลังใช้งานอยู่ ข้อมูลของแต่ละแอปจะอยู่ในอุปกรณ์นี้เท่านั้น ระบบจะแชร์เวลารวมรายวันเมื่อคุณอนุญาตเท่านั้น';

  @override
  String get appTimeWayland =>
      'Denoti ระบุแอปที่กำลังใช้งานอยู่ในเซสชัน Wayland นี้ไม่ได้ คุณสามารถใช้ตัวจับเวลาในงานหรือเปลี่ยนไปใช้เซสชัน X11 ได้';

  @override
  String get appTimeIdle =>
      'การบันทึกเวลาจะหยุดชั่วคราวเมื่อไม่มีการใช้งานนาน 5 นาที';

  @override
  String get appTimeWaiting => 'ลองใช้แอปอื่นสักครู่แล้วกลับมาที่นี่';

  @override
  String get appTimeError => 'อัปเดตการติดตามเวลาไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get appTimeManual =>
      'หากต้องการบันทึกเวลาด้วยตนเอง ให้เริ่มตัวจับเวลาในงาน';

  @override
  String get appTimeTasks => 'ไปที่รายการงาน';

  @override
  String get appTimeLink => 'เชื่อมโยงกับไดอารี';

  @override
  String get appTimeByArea => 'แยกตามด้าน';

  @override
  String get appTimeUnlinked => 'ไม่ได้เชื่อมโยง';

  @override
  String get appTimeAutomatic => 'เวลาใช้งานแอปทั้งหมดจะนับรวมในด้านที่เลือก';

  @override
  String get appTimeDuringTask =>
      'นับเฉพาะเวลาที่ใช้แอปขณะที่ตัวจับเวลาของงานที่เลือกหรืองานย่อยของงานนั้นทำงานอยู่ โดยไม่เปลี่ยนแปลงตัวจับเวลา';

  @override
  String get appTimeSelectApps => 'เลือกแอป';

  @override
  String get appTimeFilterHint =>
      'เลือกแอปทีละรายการโดยไม่รวมหมวดหมู่และเว็บไซต์ รายงานจะแสดงเวลาใช้งานแอปทั้งหมดแยกจากเวลาที่จับไว้';

  @override
  String get appTimeNoTask => 'ไม่ระบุงาน';

  @override
  String get appTimeLinkError => 'เปลี่ยนการเชื่อมโยงไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get appTimeAllApps => 'แอปทั้งหมด';

  @override
  String get appRules => 'กฎที่ใช้ร่วมกัน';

  @override
  String get appRuleName => 'ชื่อกฎ';

  @override
  String get appRuleCreate => 'สร้างกฎที่ใช้ร่วมกัน';

  @override
  String get appRuleUse => 'ใช้กฎ';

  @override
  String get appRulesHint =>
      'ชื่อกฎ ขีดจำกัดเวลา การเตือน และการเชื่อมโยงกับไดอารีจะซิงค์ระหว่างอุปกรณ์ที่ยืนยันแล้ว เลือกแอปแยกกันในแต่ละอุปกรณ์ เวลาใช้งานและการตั้งค่าการบล็อกจะอยู่ในอุปกรณ์แต่ละเครื่องเท่านั้น';

  @override
  String get appRuleStop => 'ยกเลิกการเชื่อมโยงแอป';

  @override
  String get appRuleStopHint => 'การตั้งค่าปัจจุบันจะยังอยู่ในอุปกรณ์นี้';

  @override
  String get appRuleDelete => 'ลบกฎนี้ออกจากทุกอุปกรณ์ไหม';

  @override
  String get appRulePending => 'ตรวจสอบการเปลี่ยนแปลง';

  @override
  String get appRulesUpdate =>
      'หากต้องการใช้กฎร่วมกัน ให้อัปเดต Denoti บนอุปกรณ์ทั้งสองเครื่องและบนเซิร์ฟเวอร์';

  @override
  String get appRulesOffline => 'เปิดการซิงค์ไดอารีเพื่อใช้กฎร่วมกัน';

  @override
  String get appRulePrivate => 'ไม่สามารถแชร์การเชื่อมโยงนี้กับอุปกรณ์อื่นได้';

  @override
  String get appLimits => 'ขีดจำกัดเวลา';

  @override
  String get appLimit => 'ขีดจำกัดเวลา';

  @override
  String get appLimitAdd => 'เพิ่มขีดจำกัด';

  @override
  String get appLimitRemove => 'ลบขีดจำกัด';

  @override
  String get appLimitDaily => 'ต่อวัน';

  @override
  String get appLimitWeekly => 'ต่อสัปดาห์';

  @override
  String get appLimitMonthly => 'ต่อเดือน';

  @override
  String get appLimitCustom => 'กำหนดช่วงเวลาเอง';

  @override
  String get appLimitGoal => 'เป้าหมายในช่วงนี้';

  @override
  String get appLimitLeft => 'เวลาที่เหลือ';

  @override
  String get appLimitReached => 'ถึงขีดจำกัดแล้ว';

  @override
  String get appLimitOver => 'เวลาที่ใช้เกิน';

  @override
  String get appLimitUpcoming => 'ยังไม่เริ่ม';

  @override
  String get appLimitEnded => 'สิ้นสุดช่วงเวลาแล้ว';

  @override
  String get appLimitUsed => 'เวลาที่ใช้';

  @override
  String get appLimitHint =>
      'ขีดจำกัดจะแสดงเวลาที่คุณใช้แอปในช่วงที่เลือก คุณยังใช้แอปได้แม้จะถึงขีดจำกัดแล้ว';

  @override
  String get appLimitSelect =>
      'เลือกเพียงหนึ่งแอปโดยไม่เลือกหมวดหมู่หรือเว็บไซต์';

  @override
  String get appLimitError => 'อัปเดตขีดจำกัดไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get appLimitMax => 'สูงสุด';

  @override
  String get appLimitAtEnd => 'เมื่อถึงขีดจำกัด';

  @override
  String get appLimitNotifyHint =>
      'เราจะแจ้งให้ทราบเมื่อหมดเวลา คุณเลือกรับการแจ้งเตือนล่วงหน้าได้ด้วย';

  @override
  String appLimitWarning(int minutes) {
    return 'เหลืออีก $minutes นาทีก่อนถึงขีดจำกัด';
  }

  @override
  String get appLimitRestrict => 'จำกัดการเข้าถึง';

  @override
  String get appLimitRestricted => 'จำกัดการเข้าถึงแล้ว';

  @override
  String appLimitRestore(String date) {
    return 'คุณจะใช้แอปได้อีกครั้งในวันที่ $date เวลา 00:00 น.';
  }

  @override
  String get appLimitRestrictHint =>
      'เมื่อหมดเวลา เวลาหน้าจอจะบล็อกการเข้าถึงแอปนี้';

  @override
  String get appLimitAlertsOnly => 'แจ้งเตือนเท่านั้น';

  @override
  String get appLimitRestrictError =>
      'ตั้งค่าการจำกัดไม่ได้ โปรดตรวจสอบสิทธิ์เข้าถึงเวลาหน้าจอแล้วลองอีกครั้ง';

  @override
  String get appLimitGoalHint =>
      'สำหรับช่วงเวลาที่นานกว่า 7 วัน อุปกรณ์นี้จะแสดงเฉพาะเวลาใช้งาน โดยไม่ส่งการแจ้งเตือนหรือบล็อกแอป';

  @override
  String get appLimitMonitorError =>
      'เปิดการแจ้งเตือนสำหรับขีดจำกัดนี้ไม่ได้ ลองปิดขีดจำกัดอื่นหรือเปลี่ยนช่วงเวลา';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get settingsJournal => 'ไดอารีของฉัน';

  @override
  String get settingsData => 'ข้อมูลของฉัน';

  @override
  String get settingsOffline => 'ใช้ได้โดยไม่ต้องต่ออินเทอร์เน็ต';

  @override
  String get settingsOn => 'เปิด';

  @override
  String get settingsOff => 'ปิด';

  @override
  String get settingsVisibleAreas => 'ในไดอารี';

  @override
  String get settingsCustomSounds => 'เสียงที่เปลี่ยน';

  @override
  String get settingsSystemSounds => 'เสียงระบบ';

  @override
  String get settingsSync => 'ซิงค์';

  @override
  String get settingsSoon => 'เร็ว ๆ นี้';

  @override
  String get settingsFree => 'ฟรี';

  @override
  String get settingsNow => 'ตอนนี้';

  @override
  String get settingsPrice => '\$5 ต่อเดือน';

  @override
  String get settingsPhone => 'เก็บในโทรศัพท์';

  @override
  String get settingsMac => 'เก็บใน Mac';

  @override
  String get settingsSyncInfo =>
      'เมื่อเปิด Denoti คุณจะได้รับการเปลี่ยนแปลงโดยอัตโนมัติ แม้อีกอุปกรณ์จะออฟไลน์อยู่';

  @override
  String get protectTitle => 'การป้องกันแอป';

  @override
  String get protectEnabled => 'ไดอารีได้รับการป้องกันแล้ว';

  @override
  String get protectDisabled => 'เข้าใช้โดยไม่ต้องใส่รหัสผ่าน';

  @override
  String get protectIntro =>
      'ตั้งรหัสผ่านเพื่อให้มีเพียงคุณที่เปิดไดอารีบนอุปกรณ์นี้ได้';

  @override
  String get protectLocal => 'รหัสผ่านใช้ได้เฉพาะบนอุปกรณ์นี้';

  @override
  String get protectUnlocking => 'การปลดล็อก';

  @override
  String get protectAppPassword => 'รหัสผ่านแอป';

  @override
  String get protectPassword => 'รหัสผ่าน';

  @override
  String get protectCreate => 'ตั้งรหัสผ่าน';

  @override
  String get protectChange => 'เปลี่ยนรหัสผ่าน';

  @override
  String get protectDisable => 'ปิดการป้องกัน';

  @override
  String get protectDisableHint =>
      'เมื่อปิดการป้องกันแล้ว จะเปิดไดอารีได้โดยไม่ต้องใส่รหัสผ่าน';

  @override
  String get protectBioHint => 'ใช้แทนการป้อนรหัสผ่าน';

  @override
  String get protectBioUnavailable => 'ใช้ข้อมูลชีวมิติไม่ได้ โปรดใช้รหัสผ่าน';

  @override
  String get protectBioReason => 'ยืนยันตัวตนเพื่อเปิดไดอารีใน Denoti';

  @override
  String get protectConfirm => 'ยืนยันตัวตน';

  @override
  String get protectAuto => 'ล็อกอัตโนมัติ';

  @override
  String get protectWhen => 'ต้องการให้ล็อกเมื่อใดหลังออกจากแอป';

  @override
  String get protectNow => 'ทันที';

  @override
  String get protectOne => 'หลังจาก 1 นาที';

  @override
  String get protectFive => 'หลังจาก 5 นาที';

  @override
  String get protectLock => 'ล็อกตอนนี้';

  @override
  String get protectNew => 'รหัสผ่านใหม่';

  @override
  String get protectHeading => 'รหัสผ่านไดอารี';

  @override
  String get protectCurrent => 'รหัสผ่านปัจจุบัน';

  @override
  String get protectRepeat => 'ป้อนรหัสผ่านอีกครั้ง';

  @override
  String get protectMinimum => 'อย่างน้อย 8 ตัวอักษร';

  @override
  String get protectMatches => 'รหัสผ่านตรงกัน';

  @override
  String get protectMismatch => 'รหัสผ่านไม่ตรงกัน';

  @override
  String get protectSave => 'บันทึกรหัสผ่าน';

  @override
  String get protectSaved => 'บันทึกรหัสผ่านแล้ว';

  @override
  String get protectChanged => 'เปลี่ยนรหัสผ่านแล้ว';

  @override
  String get protectNext => 'ครั้งต่อไปให้ป้อนรหัสผ่านใหม่';

  @override
  String get protectCheck => 'ทดสอบการล็อก';

  @override
  String get protectCheckHint => 'ล็อกไดอารีตอนนี้เพื่อดูหน้าจอเข้าใช้งาน';

  @override
  String get protectLocked => 'ไดอารีถูกล็อก';

  @override
  String get protectEnter => 'ป้อนรหัสผ่านแอป';

  @override
  String get protectOpen => 'เปิดไดอารี';

  @override
  String get protectInvalid => 'รหัสผ่านไม่ถูกต้อง โปรดลองอีกครั้ง';

  @override
  String get protectWait =>
      'ลองหลายครั้งเกินไป โปรดรอสักครู่หรือกู้คืนสิทธิ์การเข้าถึง';

  @override
  String get protectForgot => 'ลืมรหัสผ่านใช่ไหม';

  @override
  String get protectRecover => 'กู้คืนสิทธิ์การเข้าถึง';

  @override
  String get protectRecoveryHint =>
      'คุณรีเซ็ตรหัสผ่านได้โดยยืนยันตัวตนผ่านระบบ ทุกคนที่รู้รหัสปลดล็อกหรือรหัสผ่านของอุปกรณ์ก็ทำได้เช่นกัน';

  @override
  String get protectRecoveryReason => 'ยืนยันตัวตนเพื่อรีเซ็ตรหัสผ่าน Denoti';

  @override
  String get protectRecoveryFailed =>
      'ยืนยันตัวตนไม่ได้ โปรดตรวจสอบการตั้งค่าความปลอดภัยของอุปกรณ์';

  @override
  String get protectError => 'ตรวจสอบการป้องกันไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get protectShow => 'แสดงรหัสผ่าน';

  @override
  String get protectHide => 'ซ่อนรหัสผ่าน';

  @override
  String get protectBiometrics => 'ข้อมูลชีวมิติ';

  @override
  String protectBiometricLogin(String method) {
    return 'เข้าใช้ด้วย $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'ป้อนรหัสผ่านแอปหรือใช้ $method';
  }

  @override
  String protectNextBio(String method) {
    return 'ครั้งต่อไปให้ป้อนรหัสผ่านใหม่หรือใช้ $method';
  }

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
  String get saveError => 'บันทึกไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get readError => 'อ่านบันทึกไม่ได้ ข้อมูลของคุณยังอยู่ในอุปกรณ์นี้';

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get themeTitle => 'ธีม';

  @override
  String get themeLocalOnly => 'ธีมเฉพาะอุปกรณ์นี้';

  @override
  String get themeLocalHint => 'ปิดเพื่อกลับไปใช้ธีมล่าสุดของบัญชี';

  @override
  String get themeSharedHint =>
      'ขณะนี้ใช้ธีมร่วมกัน เปิดเพื่อเก็บธีมปัจจุบันไว้ในเครื่องนี้';

  @override
  String get themeOrbit => 'วงโคจร';

  @override
  String get themePorcelain => 'พอร์ซเลน';

  @override
  String get themeShchedryk => 'เชดริก';

  @override
  String get themeAfterglow => 'แสงยามเย็น';

  @override
  String get themeMatcha => 'มัทฉะ';

  @override
  String get themeStandard => 'มาตรฐาน';

  @override
  String get themeHoliday => 'เทศกาล';

  @override
  String themeBase(String name) {
    return 'ธีมหลัก · $name';
  }

  @override
  String themeActive(String name) {
    return 'ตอนนี้ · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return 'กลับไปใช้ธีม “$name” ในวันที่ $date';
  }

  @override
  String themeUntil(String date) {
    return 'ถึงสิ้นวันที่ $date';
  }

  @override
  String get holidayEnabled => 'เปลี่ยนธีมตามเทศกาล';

  @override
  String get holidayHint => 'ตั้งแต่ 7 วันก่อนถึง 7 วันหลังเทศกาล';

  @override
  String get holidayCalendar => 'ปฏิทินเทศกาล';

  @override
  String get holidayAutomatic => 'อัตโนมัติ';

  @override
  String get holidayInternational => 'วันสำคัญสากล';

  @override
  String holidayDeviceRegion(String name) {
    return 'ภูมิภาคของอุปกรณ์ · $name';
  }

  @override
  String get holidayLanguageHint => 'ภาษาของแอปจะไม่เปลี่ยน';

  @override
  String get holidayRegionSearch => 'ประเทศหรือภูมิภาค';

  @override
  String get holidayRegions => 'ประเทศและภูมิภาค';

  @override
  String get holidayNow => 'ตอนนี้';

  @override
  String get holidayUpNext => 'ธีมถัดไป';

  @override
  String holidayFrom(String date, String name) {
    return 'ตั้งแต่ $date — $name';
  }

  @override
  String get holidayPreview => 'ดูตัวอย่าง';

  @override
  String get holidayPreviewAction => 'ดูตัวอย่างธีม';

  @override
  String get holidayPreviewTitle => 'ตัวอย่างธีม';

  @override
  String get holidayBrowse => 'ทุกเทศกาล';

  @override
  String get holidayCatalog => 'ธีมเทศกาล';

  @override
  String get holidayPreviewHint => 'การดูตัวอย่างจะไม่เปลี่ยนธีมหลัก';

  @override
  String get holidaySearch => 'ชื่อเทศกาล';

  @override
  String get holidayEndPreview => 'ปิดตัวอย่าง';

  @override
  String get holidayDisable => 'ปิดธีมเทศกาล';

  @override
  String get holidayEmpty => 'ยังไม่มีธีมเทศกาล';

  @override
  String get holidayEmptyHint =>
      'เมื่อมีธีมแรกแล้ว คุณจะเปิดการเปลี่ยนธีมอัตโนมัติได้ที่นี่';

  @override
  String get holidayBackToStandard => 'กลับไปที่ธีมมาตรฐาน';

  @override
  String get holidayNoResults => 'ไม่พบผลลัพธ์';

  @override
  String get holidayNoUpcoming => 'ยังไม่มีกำหนดเปลี่ยนธีม';

  @override
  String get holidayLocalHint => 'บันทึกธีมและปฏิทินไว้ในอุปกรณ์นี้';

  @override
  String get holidaySharedHint =>
      'ธีมและปฏิทินวันหยุดจะซิงค์กันระหว่างอุปกรณ์ที่รองรับ';

  @override
  String get holidayNewYear => 'วันขึ้นปีใหม่';

  @override
  String get holidayChristmas => 'วันคริสต์มาส';

  @override
  String get holidayEaster => 'วันอีสเตอร์';

  @override
  String get holidayValentinesDay => 'วันวาเลนไทน์';

  @override
  String get holidayHalloween => 'วันฮาโลวีน';

  @override
  String get holidayLabourDay => 'วันแรงงาน';

  @override
  String get holidayPolandConstitution => 'วันรัฐธรรมนูญโปแลนด์';

  @override
  String get holidayVyshyvanka => 'วันเสื้อปักยูเครน';

  @override
  String get holidayUkraineConstitution => 'วันรัฐธรรมนูญยูเครน';

  @override
  String get holidayUkraineIndependence => 'วันประกาศอิสรภาพของยูเครน';

  @override
  String get holidaySaintNicholas => 'วันนักบุญนิโคลัส';

  @override
  String get holidaySpringFestival => 'ตรุษจีน';

  @override
  String get holidaySeollal => 'ซอลลัล';

  @override
  String get holidayTet => 'เต๊ต';

  @override
  String get holidaySongkran => 'สงกรานต์';

  @override
  String get holidayEidAlFitr => 'วันอีดิ้ลฟิตริ';

  @override
  String get holidayEidAlAdha => 'วันอีดิ้ลอัฎฮา';

  @override
  String get holidayDiwali => 'เทศกาลดิวาลี';

  @override
  String get holidayHoli => 'เทศกาลโฮลี';

  @override
  String get holidayThanksgiving => 'วันขอบคุณพระเจ้า';

  @override
  String get holidayCanadaDay => 'วันชาติแคนาดา';

  @override
  String get holidayUsIndependence => 'วันประกาศอิสรภาพของสหรัฐฯ';

  @override
  String get holidayQuebecNationalDay => 'วันชาติควิเบก';

  @override
  String get holidayBastilleDay => 'วันชาติฝรั่งเศส';

  @override
  String get holidayKingsDay => 'วันกษัตริย์เนเธอร์แลนด์';

  @override
  String get holidayBelgiumNationalDay => 'วันชาติเบลเยียม';

  @override
  String get holidayGermanUnity => 'วันเอกภาพเยอรมัน';

  @override
  String get holidayPolandIndependence => 'วันประกาศอิสรภาพของโปแลนด์';

  @override
  String get holidayItalyRepublic => 'วันสาธารณรัฐอิตาลี';

  @override
  String get holidayFerragosto => 'แฟร์ราโกสโต';

  @override
  String get holidayThreeKings => 'วันสามกษัตริย์';

  @override
  String get holidaySpainNationalDay => 'วันชาติสเปน';

  @override
  String get holidayPortugalFreedom => 'วันเสรีภาพ';

  @override
  String get holidayPortugalDay => 'วันโปรตุเกส';

  @override
  String get holidayBrazilCarnival => 'เทศกาลคาร์นิวัลบราซิล';

  @override
  String get holidayBrazilIndependence => 'วันประกาศอิสรภาพของบราซิล';

  @override
  String get holidayMexicoIndependence => 'วันประกาศอิสรภาพของเม็กซิโก';

  @override
  String get holidayDayOfTheDead => 'วันแห่งผู้ล่วงลับ';

  @override
  String get holidayLanternFestival => 'เทศกาลโคมไฟ';

  @override
  String get holidayDragonBoat => 'เทศกาลเรือมังกร';

  @override
  String get holidayMidAutumn => 'เทศกาลไหว้พระจันทร์';

  @override
  String get holidayChuseok => 'ชูซอก';

  @override
  String get holidayGreeneryDay => 'วันสีเขียว';

  @override
  String get holidayChildrensDay => 'วันเด็ก';

  @override
  String get holidayMarineDay => 'วันแห่งทะเล';

  @override
  String get holidayMountainDay => 'วันแห่งภูเขา';

  @override
  String get holidayHangulDay => 'วันฮันกึล';

  @override
  String get holidayTetTrungThu => 'เทศกาลไหว้พระจันทร์เวียดนาม';

  @override
  String get holidayVietnamIndependence => 'วันชาติเวียดนาม';

  @override
  String get holidayLoyKrathong => 'ลอยกระทง';

  @override
  String get holidayIndiaRepublic => 'วันสาธารณรัฐอินเดีย';

  @override
  String get holidayIndiaIndependence => 'วันเอกราชอินเดีย';

  @override
  String get holidayDurgaPuja => 'เทศกาลทุรคาบูชา';

  @override
  String get holidayBengaliNewYear => 'วันปีใหม่เบงกาลี';

  @override
  String get holidayNyepi => 'วันนีปี';

  @override
  String get holidayWaisak => 'วันวิสาขบูชา';

  @override
  String get holidayIndonesiaIndependence => 'วันเอกราชอินโดนีเซีย';

  @override
  String get holidayBangladeshIndependence => 'วันเอกราชบังกลาเทศ';

  @override
  String get holidayUaeUnion => 'วันสหภาพสหรัฐอาหรับเอมิเรตส์';

  @override
  String get holidayShamElNessim => 'ชาม เอล-เนสซิม';

  @override
  String get holidayTurkeyChildren => 'วันอธิปไตยแห่งชาติและวันเด็ก';

  @override
  String get holidayTurkeyRepublic => 'วันสาธารณรัฐตุรกี';

  @override
  String get holidaySaintDavid => 'วันนักบุญเดวิด';

  @override
  String get holidaySaintGeorge => 'วันนักบุญจอร์จ';

  @override
  String get holidayWomensDay => 'วันสตรีสากล';

  @override
  String get holidaySaintPatrick => 'วันนักบุญแพทริก';

  @override
  String get holidayAprilFools => 'วันเมษาหน้าโง่';

  @override
  String get holidayInternationalCatDay => 'วันแมวสากล';

  @override
  String get holidayInternationalDogDay => 'วันสุนัขสากล';

  @override
  String get holidayWorldTourismDay => 'วันท่องเที่ยวโลก';

  @override
  String get holidayInternationalCoffeeDay => 'วันกาแฟสากล';

  @override
  String get holidayInternationalMusicDay => 'วันดนตรีสากล';

  @override
  String get holidayWorldSmileDay => 'วันยิ้มโลก';

  @override
  String get holidayWorldAnimalDay => 'วันสัตว์โลก';

  @override
  String get holidayWorldKindnessDay => 'วันแห่งความเมตตาโลก';

  @override
  String get holidayInternationalMensDay => 'วันผู้ชายสากล';

  @override
  String get holidayInternationalHappinessDay => 'วันความสุขสากล';

  @override
  String get holidayWorldHealthDay => 'วันอนามัยโลก';

  @override
  String get holidayEarthDay => 'วันคุ้มครองโลก';

  @override
  String get holidayWorldBookDay => 'วันหนังสือโลก';

  @override
  String get holidayMothersDay => 'วันแม่';

  @override
  String get holidayInternationalFamilyDay => 'วันครอบครัวสากล';

  @override
  String get holidayWorldOceansDay => 'วันมหาสมุทรโลก';

  @override
  String get holidayFathersDay => 'วันพ่อ';

  @override
  String get holidayInternationalYogaDay => 'วันโยคะสากล';

  @override
  String get holidayInternationalFriendshipDay => 'วันมิตรภาพสากล';

  @override
  String get holidayInternationalPeaceDay => 'วันสันติภาพสากล';

  @override
  String get holidayWorldMentalHealthDay => 'วันสุขภาพจิตโลก';

  @override
  String get holidayWorldChildrensDay => 'วันเด็กสากล';

  @override
  String get holidayWorldMeditationDay => 'วันสมาธิโลก';

  @override
  String get holidayUkraineUnity => 'วันเอกภาพของยูเครน';

  @override
  String get holidayUkraineTrinity => 'วันเพนเทคอสต์';

  @override
  String get holidayIvanKupala => 'เทศกาลอีวาน คูปาลา';

  @override
  String get holidayUkraineStatehood => 'วันความเป็นรัฐของยูเครน';

  @override
  String get holidayUkraineFlag => 'วันธงชาติยูเครน';

  @override
  String get holidayUkraineDefenders => 'วันผู้พิทักษ์ยูเครน';

  @override
  String get holidayUkraineArmedForces => 'วันกองทัพยูเครน';

  @override
  String get holidayBirthday => 'วันเกิด';

  @override
  String get holidayBirthdaySet => 'ตั้งวันที่';

  @override
  String get holidayBirthdayHint =>
      'บันทึกเฉพาะวันและเดือน ธีมจะแสดงบนอุปกรณ์นี้เฉพาะวันเกิดของคุณเท่านั้น';

  @override
  String get holidayBirthdayRemove => 'ลบวันที่';

  @override
  String get language => 'ภาษา';

  @override
  String get systemLanguage => 'ภาษาของระบบ';

  @override
  String get languageSyncHint =>
      'การตั้งค่าภาษาจะซิงค์ผ่านบัญชี เมื่อเลือก “ภาษาของระบบ” แต่ละเครื่องจะใช้ภาษาของตัวเอง';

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
  String get weekEmpty => 'เพิ่มรายการแรกเพื่อดูสถิติ';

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
  String get statsAllTime => 'ตลอดเวลา';

  @override
  String get statsCustomDates => 'กำหนดวันที่';

  @override
  String get statsEmptyRange => 'ไม่มีข้อมูลในวันเหล่านี้';

  @override
  String get statsCompare => 'เทียบกับช่วงก่อนหน้า';

  @override
  String get statsReset => 'รีเซ็ต';

  @override
  String get statsAreas => 'ด้านต่าง ๆ';

  @override
  String get statsMyAi => 'AI ของฉัน';

  @override
  String get statsCards => 'ปรับตัวชี้วัด';

  @override
  String get statsByArea => 'ตัวชี้วัดรายด้าน';

  @override
  String get statsCompletedDaily => 'เสร็จต่อวัน';

  @override
  String get statsRemaining => 'คงเหลือ';

  @override
  String get statsMultiHint => 'แตะชื่อเพื่อเลือกด้านเดียวหรือติ๊กหลายด้าน';

  @override
  String get statsSeparate => 'เวลาโฟกัสและเวลาจับเวลานับแยกกัน';

  @override
  String get statsLow => 'น้อยสุด';

  @override
  String get statsHigh => 'มากสุด';

  @override
  String get statsDaily => 'รายวัน';

  @override
  String get statsSavedTimers => 'เวลาจากตัวจับเวลาที่บันทึกไว้';

  @override
  String get statsTimerHint =>
      'เมื่อทำงานเสร็จ ตัวจับเวลาจะหยุดชั่วคราวและระบบจะเก็บเวลาที่บันทึกไว้';

  @override
  String get statsShortGoals => 'เป้าหมาย';

  @override
  String get statsShortFocus => 'สมาธิ';

  @override
  String get statsShortMeetings => 'การประชุม';

  @override
  String get statsAiIntro =>
      'เลือกช่วงเวลา ด้านต่าง ๆ และตัวชี้วัด ตรวจดูรายงานแล้วคัดลอกพร้อมคำสั่งไปวางในแชตกับ AI ของคุณ';

  @override
  String get statsAiPrompt =>
      'นี่คือรายงานจากบันทึกของฉันใน Denoti โปรดตอบเป็นภาษาไทยโดยใช้เฉพาะข้อมูลที่แสดง หากฉันแนบคำถามมาด้วย ให้ตอบคำถามนั้นก่อน ชี้ให้เห็นรูปแบบที่พบ เปรียบเทียบช่วงเวลาหากทำได้ และแนะนำสิ่งที่ทำได้จริง 2 ข้อเป็นขั้นตอนถัดไป ระบุว่าข้อมูลส่วนใดขาดหายไปและอย่าถือว่าค่าที่หายไปเท่ากับศูนย์';

  @override
  String get statsAiNoteCount => 'จำนวนโน้ต';

  @override
  String get statsAiDaysWithData => 'เฉพาะวันที่มีข้อมูล';

  @override
  String get statsAiWeeklyGoals => 'เป้าหมายรายสัปดาห์';

  @override
  String get statsAiSummary => 'สรุป';

  @override
  String get statsAiMetrics => 'รวมในรายงาน';

  @override
  String get statsAiQuestion => 'คำถามสำหรับ AI';

  @override
  String get statsAiTemplates => 'ตัวอย่างคำถาม';

  @override
  String get statsAiPatterns => 'ค้นหารูปแบบ';

  @override
  String get statsAiCompare => 'เปรียบเทียบช่วงเวลา';

  @override
  String get statsAiPlan => 'เสนอแผน';

  @override
  String get statsAiNoQuestion => 'ไม่ระบุคำถาม';

  @override
  String get statsAiExcluded => 'ข้อมูลที่ไม่รวมในรายงาน';

  @override
  String get statsAiPrivate =>
      'ข้อความในบันทึกและโน้ต ไฟล์แนบ ชื่องานและชื่อด้านที่สร้างเอง ตัวติดตามส่วนตัว ข้อมูลจาก Apple Health เวลาหน้าจอ และกิจกรรมในปฏิทิน สำหรับ “ความสัมพันธ์” จะรวมเฉพาะคะแนนที่ให้ด้วยรูปหัวใจ';

  @override
  String get statsAiOpen => 'ดูตัวอย่างรายงาน';

  @override
  String get statsAiPreview => 'ตัวอย่าง';

  @override
  String get statsAiMissing => '—  ไม่มีค่าสำหรับวันนี้';

  @override
  String get statsAiSelect => 'เลือกอย่างน้อยหนึ่งตัวชี้วัด';

  @override
  String get statsAiNoData => 'ไม่มีข้อมูลสำหรับรายงาน';

  @override
  String get statsAiCopied => 'คัดลอกรายงานแล้ว';

  @override
  String get statsAiFailed => 'แชร์รายงานไม่ได้ ลองใช้วิธีอื่น';

  @override
  String get statsOverview => 'ภาพรวม';

  @override
  String get calendarAll => 'ทุกด้าน';

  @override
  String get calendarDots => 'จุด';

  @override
  String get calendarScores => 'คะแนน';

  @override
  String get calendarFaces => 'สีหน้า';

  @override
  String get calendarFilter => 'ด้าน';

  @override
  String get calendarFilterHint => 'ต้องการให้แสดงอะไรใต้วันที่?';

  @override
  String get calendarMood => 'อารมณ์ประจำวัน';

  @override
  String get calendarUnrated => 'ยังไม่ให้คะแนน';

  @override
  String get calendarAreaEmpty => 'ไม่มีบันทึกด้านนี้ในวันนั้น';

  @override
  String get calendarDotsHint => 'จุดแสดงวันที่มีบันทึก';

  @override
  String get calendarHeartHint => 'หัวใจแสดงคะแนนของวันนั้น';

  @override
  String get calendarAreaScore => 'คะแนนรายด้าน';

  @override
  String get calendarDayDetails => 'บันทึกประจำวัน';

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

  @override
  String get areas => 'ด้านต่าง ๆ ของชีวิต';

  @override
  String get manageAreas => 'จัดการด้านต่าง ๆ';

  @override
  String get manage => 'จัดการ';

  @override
  String get addArea => 'เพิ่มด้านใหม่';

  @override
  String get editArea => 'แก้ไขด้านนี้';

  @override
  String get areaName => 'ชื่อ';

  @override
  String get areaExample => 'เช่น การอ่าน';

  @override
  String get areaScale => 'วิธีให้คะแนน';

  @override
  String get faces => 'สีหน้า';

  @override
  String get points => 'คะแนน 1–5';

  @override
  String get hearts => 'หัวใจ';

  @override
  String get heartLow => 'มีปัญหา';

  @override
  String get heartHigh => 'อยู่ด้วยกัน';

  @override
  String get scaleHint =>
      'คะแนนใหม่จะใช้วิธีนี้ ส่วนคะแนนที่ให้ไว้แล้วจะคงรูปแบบเดิม';

  @override
  String get metricName => 'ช่องตัวเลขเพิ่มเติม';

  @override
  String get metricExample => 'เช่น จำนวนหน้า';

  @override
  String get unit => 'หน่วย';

  @override
  String get showInJournal => 'แสดงในไดอารี';

  @override
  String get saveArea => 'บันทึกด้านนี้';

  @override
  String get emptyName => 'กรอกชื่อ';

  @override
  String get duplicateName => 'มีด้านที่ใช้ชื่อนี้อยู่แล้ว';

  @override
  String get hidden => 'ซ่อนอยู่';

  @override
  String get moveUp => 'เลื่อนขึ้น';

  @override
  String get moveDown => 'เลื่อนลง';

  @override
  String get work => 'งาน';

  @override
  String get sport => 'ออกกำลังกาย';

  @override
  String get love => 'ความสัมพันธ์';

  @override
  String get sleep => 'การนอน';

  @override
  String get duration => 'ระยะเวลา';

  @override
  String get minutes => 'นาที';

  @override
  String get hours => 'ชม.';

  @override
  String get walk => 'เดินเล่น';

  @override
  String get draft => 'ฉบับร่าง';

  @override
  String get savedState => 'บันทึกแล้ว';

  @override
  String get dayEdit => 'แก้ไข';

  @override
  String get dayDiscard => 'ทิ้งการเปลี่ยนแปลง';

  @override
  String get dayDiscardTitle => 'ทิ้งฉบับร่างไหม';

  @override
  String get dayDiscardHint =>
      'การเปลี่ยนแปลงที่ยังไม่ได้บันทึกของวันนั้นจะหายไป แต่รายการที่บันทึกไว้จะยังอยู่';

  @override
  String get dayDelete => 'ลบรายการ';

  @override
  String dayDeleteTitle(String date) {
    return 'ลบรายการวันที่ $date ไหม';
  }

  @override
  String get dayDeleteHint =>
      'อารมณ์ ข้อความในบันทึก คะแนนและความคิดเห็นของแต่ละด้าน รวมถึงฉบับร่างของวันนั้นจะถูกลบ โน้ตที่เชื่อมโยงและประวัติการติดตามจะยังอยู่ การดำเนินการนี้ไม่สามารถย้อนกลับได้';

  @override
  String get dayDeleted => 'ลบรายการแล้ว';

  @override
  String get dayDraftError => 'บันทึกฉบับร่างลงในอุปกรณ์ไม่ได้';

  @override
  String get dayInvalidFields => 'ตรวจสอบค่าในช่องของแต่ละด้าน';

  @override
  String get dayDeleteError => 'ลบรายการไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get dayActions => 'จัดการรายการ';

  @override
  String get dayReadOnly => 'ดูได้อย่างเดียว';

  @override
  String get dayOlderDrafts => 'ฉบับร่างก่อนหน้า';

  @override
  String get dayReadOnlyHint => 'แก้ไขได้เฉพาะรายการของวันนี้และ 5 วันก่อนหน้า';

  @override
  String get dayGoalAdd => 'เพิ่มเป้าหมาย';

  @override
  String get dayGoalHint => 'เช่น เดินเล่นสัปดาห์ละ 3 ครั้ง';

  @override
  String get dayGoalWalk => 'เดินให้มากขึ้น';

  @override
  String get dayGoalWork => 'โน้ตเรื่องงาน';

  @override
  String get dayGoalFrequency => 'จำนวนวันต่อสัปดาห์';

  @override
  String get dayGoalMinutes => 'ระยะเวลาเดินขั้นต่ำต่อครั้ง';

  @override
  String get dayGoalSave => 'บันทึกเป้าหมาย';

  @override
  String get dayGoalEdit => 'แก้ไขเป้าหมาย';

  @override
  String get dayGoalRemove => 'ลบเป้าหมาย';

  @override
  String get dayGoalRule => 'นับเฉพาะรายการของสัปดาห์นี้ที่บันทึกแล้ว';

  @override
  String get dayGoalError => 'อัปเดตเป้าหมายไม่ได้ โปรดลองอีกครั้ง';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count จาก $target';
  }

  @override
  String get dayGoalWeek => 'เป้าหมายประจำสัปดาห์';

  @override
  String get areaNote => 'โน้ต';

  @override
  String get invalidNumber => 'กรอกจำนวนเต็ม';

  @override
  String get manageHint => 'แตะด้านที่ต้องการแก้ไข ลากที่จับเพื่อเปลี่ยนลำดับ';

  @override
  String get removeArea => 'ลบด้านนี้';

  @override
  String get removeAreaHint =>
      'บันทึกเดิมจะยังอยู่ คุณกู้คืนด้านนี้ได้จาก “เพิ่มด้านใหม่”';

  @override
  String get removeCycleHint => 'การเตือนรอบเดือนจะถูกปิดด้วย';

  @override
  String get removeLoveHint => 'ตัวนับอีโมจิจะถูกปิด';

  @override
  String get dragArea => 'ลากเพื่อเปลี่ยนลำดับ';

  @override
  String get areaTemplates => 'ด้านที่มีให้เลือก';

  @override
  String get restoreArea => 'กู้คืนด้านนี้';

  @override
  String get customArea => 'ด้านที่กำหนดเอง';

  @override
  String get removedAreas => 'ด้านที่ลบแล้ว';

  @override
  String get activeArea => 'เพิ่มแล้ว';

  @override
  String get enableArea => 'เพิ่มในไดอารี';

  @override
  String get privateTrackers => 'ตัวติดตาม';

  @override
  String get privacyHint =>
      'เมื่อเปิดการซิงค์ การตั้งค่าและค่ารายวันของตัวนับจะซิงค์ระหว่างอุปกรณ์ที่ยืนยันแล้ว ข้อมูลรอบเดือนจะอยู่ในอุปกรณ์นี้เท่านั้น';

  @override
  String get emojiCounter => 'ตัวนับ';

  @override
  String get counterHint =>
      'แสดงในด้านความสัมพันธ์ เลือกสัญลักษณ์ที่คุณรู้ความหมายเพียงคนเดียว';

  @override
  String get counterStats => 'ประวัติการนับ';

  @override
  String get counterUp => 'เพิ่มหนึ่ง';

  @override
  String get counterDown => 'ลดหนึ่ง';

  @override
  String get activeDays => 'วันที่มีกิจกรรม';

  @override
  String get totalCount => 'รวม';

  @override
  String get week => 'สัปดาห์';

  @override
  String get month => 'เดือน';

  @override
  String get year => 'ปี';

  @override
  String get withEvents => 'วันที่มีเหตุการณ์';

  @override
  String get withoutEvents => 'วันอื่นที่มีบันทึก';

  @override
  String get noEvents => 'ไม่มีเหตุการณ์ที่บันทึกไว้ในช่วงนี้';

  @override
  String get cycle => 'รอบเดือน';

  @override
  String get cycleDay => 'วันที่ของรอบเดือน';

  @override
  String get periodDay => 'วันที่มีประจำเดือน';

  @override
  String get estimatedStart => 'คาดว่าครั้งถัดไปจะเริ่ม';

  @override
  String get estimateHint =>
      'วันที่เป็นเพียงค่าประมาณ ห้ามใช้เพื่อการคุมกำเนิด';

  @override
  String get periodStart => 'ประจำเดือนมาแล้ว';

  @override
  String get periodEnd => 'ประจำเดือนหมดแล้ว';

  @override
  String get periodHistory => 'ปฏิทินประจำเดือน';

  @override
  String get periodOverlap =>
      'ตรวจสอบวันที่อีกครั้ง ช่วงที่มีประจำเดือนต้องไม่ซ้อนกันและต้องไม่เริ่มในอนาคต';

  @override
  String get flow => 'ปริมาณประจำเดือน';

  @override
  String get lightFlow => 'น้อย';

  @override
  String get mediumFlow => 'ปานกลาง';

  @override
  String get heavyFlow => 'มาก';

  @override
  String get feeling => 'รู้สึกอย่างไรบ้าง';

  @override
  String get symptoms => 'อาการ';

  @override
  String get pain => 'ปวด';

  @override
  String get tired => 'อ่อนเพลีย';

  @override
  String get bloating => 'ท้องอืด';

  @override
  String get confirm => 'ยืนยัน';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get cycleDayHint =>
      'รายละเอียดจะบันทึกอัตโนมัติพร้อมกับไดอารีของวันนั้น';

  @override
  String get addPeriod => 'เพิ่มประจำเดือน';

  @override
  String get editPeriod => 'แก้ไขวันที่';

  @override
  String get startDate => 'วันที่เริ่ม';

  @override
  String get endDate => 'วันสุดท้าย';

  @override
  String get ongoing => 'ยังมีประจำเดือนอยู่';

  @override
  String get removePeriod => 'ลบวันที่';

  @override
  String get removePeriodHint => 'ลบเฉพาะวันที่ ข้อมูลรายวันจะยังอยู่';

  @override
  String get noPeriods => 'เพิ่มวันที่มีประจำเดือนครั้งล่าสุดเพื่อเริ่มติดตาม';

  @override
  String get cycleLength => 'ความยาวรอบเดือน';

  @override
  String get periodLength => 'ระยะเวลาที่มีประจำเดือน';

  @override
  String get daysUnit => 'วัน';

  @override
  String get optional => 'ไม่บังคับ';

  @override
  String get cycleHint =>
      'หากทราบ ให้กรอกจำนวนวันตามปกติ เมื่อครบ 3 รอบเดือน ระบบจะคาดการณ์จากประวัติล่าสุด';

  @override
  String get reminder => 'การเตือนส่วนตัว';

  @override
  String get reminderHint =>
      'เตือนในวันที่คาดว่าจะเริ่ม โดยไม่แสดงข้อมูลส่วนตัว';

  @override
  String get reminderBody => 'ให้เวลากับตัวเองสักครู่';

  @override
  String get reminderError =>
      'ตั้งการเตือนไม่สำเร็จ โปรดตรวจสอบสิทธิ์การแจ้งเตือน';

  @override
  String get reminderTime => 'เวลาเตือน';

  @override
  String get lengthError =>
      'กรอกจำนวนวันเป็นจำนวนเต็ม ระยะเวลาที่มีประจำเดือนต้องไม่ยาวกว่ารอบเดือน';

  @override
  String get cycleDetails => 'บันทึกประจำวัน';

  @override
  String get areaIconTitle => 'ไอคอนประจำด้าน';

  @override
  String get areaQuestionLabel => 'คำถามชวนเขียนโน้ต';

  @override
  String get areaQuestionHint => 'มีอะไรที่น่าจดจำบ้าง?';

  @override
  String get areaWorkPrompt => 'วันนี้มีอะไรที่เป็นไปด้วยดีบ้าง?';

  @override
  String get areaSportPrompt => 'การออกกำลังกายเป็นอย่างไรบ้าง?';

  @override
  String get areaLovePrompt => 'วันนี้อะไรทำให้เราใกล้ชิดกันมากขึ้น?';

  @override
  String get areaSleepPrompt => 'นอนหลับเป็นอย่างไรบ้าง?';

  @override
  String get areaPreviewTitle => 'ตัวอย่างการ์ดในไดอารี';

  @override
  String get areaCreate => 'สร้างด้านใหม่';

  @override
  String get areaCreated => 'เพิ่มด้านใหม่แล้ว';

  @override
  String get areaFieldsTitle => 'ช่องกรอกข้อมูลรายวัน';

  @override
  String get areaAddField => 'เพิ่มช่อง';

  @override
  String get areaEditField => 'แก้ไขช่อง';

  @override
  String get areaRemoveField => 'ลบช่อง';

  @override
  String get areaRemoveFieldHint =>
      'ช่องนี้จะไม่ปรากฏในรายการใหม่ แต่คำตอบเดิมจะยังอยู่';

  @override
  String get areaFieldName => 'ชื่อช่อง';

  @override
  String get areaFieldDuplicate => 'มีช่องชื่อนี้อยู่แล้ว';

  @override
  String get areaFieldKind => 'รูปแบบคำตอบ';

  @override
  String get areaFieldNumber => 'ตัวเลข';

  @override
  String get areaFieldText => 'ข้อความ';

  @override
  String get areaFieldYesNo => 'ใช่หรือไม่';

  @override
  String get areaYes => 'ใช่';

  @override
  String get areaNo => 'ไม่';

  @override
  String get areaFocus => 'เวลาที่จดจ่อกับงาน';

  @override
  String get areaMeetings => 'จำนวนครั้งที่ประชุม';

  @override
  String get areaDistance => 'ระยะทาง';

  @override
  String get areaTogether => 'เวลาที่ใช้ร่วมกัน';

  @override
  String get areaKm => 'กม.';

  @override
  String get areaExpandNote => 'ขยายโน้ต';

  @override
  String get areaApplyNote => 'กลับไปที่บันทึกประจำวัน';

  @override
  String get areaDecimalHint =>
      'กรอกตัวเลขตั้งแต่ 0 ถึง 999999 โดยมีทศนิยมได้ไม่เกิน 3 ตำแหน่ง';

  @override
  String get areaNoteLimit => 'ไม่เกิน 2,000 ตัวอักษร';

  @override
  String get areaPreviousField => 'ช่องจากรายการก่อนหน้า';

  @override
  String get areaAnswerHint => 'คำตอบของคุณ';

  @override
  String get areaFieldSample => 'ตัวอย่างในไดอารี';

  @override
  String get areaFieldOptional => 'เว้นว่างได้ทุกช่อง';

  @override
  String get areaFieldAdded => 'เพิ่มช่องแล้ว';

  @override
  String get areaGood => 'ดี';

  @override
  String get cycleNoEstimate =>
      'หากต้องการดูวันที่คาดการณ์ ให้กรอกวันเริ่มมีประจำเดือนและความยาวรอบเดือนตามปกติ หรือบันทึกวันเริ่มมีประจำเดือน 4 ครั้ง';

  @override
  String get cycleMissed =>
      'เลยวันที่คาดการณ์แล้ว เพิ่มวันที่ที่ตกหล่นเพื่อคำนวณใหม่';

  @override
  String get cycleOpen => 'เมื่อประจำเดือนหมด ให้ระบุวันสุดท้ายที่มีประจำเดือน';

  @override
  String get privateOnly =>
      'บันทึกแยกจากไดอารี รายการอื่นของวันนั้นจะไม่เปลี่ยนแปลง';

  @override
  String get editCheckIn => 'แก้ไขรายละเอียดประจำวัน';

  @override
  String get privateDraft =>
      'รวมการเปลี่ยนแปลงของวันที่เลือกที่ยังไม่ได้บันทึกไว้ด้วย';

  @override
  String get privateNoData => 'วันที่นี้ไม่มีเครื่องหมาย';

  @override
  String get editCounter => 'แก้ไขจำนวนครั้ง';

  @override
  String get privateCounterHint =>
      'เลือกวันที่เพื่อเพิ่มหรือแก้ไขจำนวนครั้ง ตั้งจำนวนเป็นศูนย์เพื่อลบเครื่องหมาย';

  @override
  String get privateRestore =>
      'เปิดตัวติดตามอีกครั้งเพื่อดูประวัติ หากต้องการรับการเตือน ให้เปิดการเตือนอีกครั้งแยกต่างหาก';

  @override
  String get privateCounterHidden =>
      'เปิดการแสดงผลด้าน “ความสัมพันธ์” เพื่อดูตัวนับใน “วันของฉัน”';

  @override
  String get voiceTitle => 'โน้ตเสียง';

  @override
  String get voiceStart => 'เริ่มอัดเสียง';

  @override
  String get voiceRecording => 'กำลังอัดเสียง';

  @override
  String get voicePaused => 'หยุดอัดเสียงชั่วคราวแล้ว';

  @override
  String get voiceResume => 'อัดเสียงต่อ';

  @override
  String get voicePause => 'หยุดอัดเสียงชั่วคราว';

  @override
  String get voiceFinish => 'จบการอัดเสียง';

  @override
  String get voicePlay => 'ฟังเสียงที่อัด';

  @override
  String get voicePausePlay => 'หยุดเล่นชั่วคราว';

  @override
  String get voiceRedo => 'อัดเสียงใหม่';

  @override
  String get voiceHint =>
      'การซิงค์เสียงต้องได้รับความยินยอมแยกต่างหาก คุณเพิ่มข้อความในบันทึกได้ด้วย';

  @override
  String get voicePermission =>
      'หากต้องการอัดโน้ตเสียง ให้ไปที่การตั้งค่าอุปกรณ์แล้วอนุญาตให้ Denoti ใช้ไมโครโฟน';

  @override
  String get voiceInterrupted =>
      'การอัดเสียงหยุดชะงัก โปรดตรวจสอบเสียงก่อนอัดต่อ';

  @override
  String get voiceTooShort => 'เสียงที่อัดสั้นเกินไป ลองอีกครั้ง';

  @override
  String get voiceLimit => 'อัดเสียงครบเวลา 10 นาทีแล้ว';

  @override
  String get voiceUnavailable =>
      'ไมโครโฟนไม่พร้อมใช้งาน โปรดตรวจสอบอุปกรณ์รับเสียง';

  @override
  String get voiceError => 'เสียงไม่พร้อมใช้งาน ลองอีกครั้ง';

  @override
  String get voiceDraftSaved => 'บันทึกเสียงไว้ในฉบับร่างของวันนั้นแล้ว';

  @override
  String get mediaNoSpace =>
      'พื้นที่จัดเก็บไม่พอ โปรดเพิ่มพื้นที่ว่างแล้วลองอีกครั้ง';

  @override
  String get mediaAttach => 'แนบกับบันทึก';

  @override
  String get mediaDiscardTitle => 'ทิ้งการเปลี่ยนแปลงไหม';

  @override
  String get mediaDiscardHint =>
      'การเปลี่ยนแปลงไฟล์แนบนี้ที่ยังไม่ได้บันทึกจะหายไป บันทึกประจำวันของคุณจะยังอยู่เหมือนเดิม';

  @override
  String get mediaDiscard => 'ทิ้งการเปลี่ยนแปลง';

  @override
  String get inkTitle => 'โน้ตลายมือ';

  @override
  String get inkPen => 'ปากกา';

  @override
  String get inkEraser => 'ยางลบ';

  @override
  String get inkUndo => 'เลิกทำ';

  @override
  String get inkRedo => 'ทำซ้ำ';

  @override
  String get inkClear => 'ล้างผืนผ้าใบ';

  @override
  String get inkPreview => 'ดูตัวอย่าง';

  @override
  String get inkEdit => 'แก้ไขภาพวาด';

  @override
  String get inkHint =>
      'เขียนด้วยปากกาสไตลัส นิ้ว หรือเมาส์ โน้ตจะถูกบันทึกเป็นภาพวาด';

  @override
  String get inkError => 'เปิดภาพวาดไม่ได้';

  @override
  String get inkColor => 'สีปากกา';

  @override
  String get inkSize => 'ความหนาของเส้น';

  @override
  String get inkLimit =>
      'วาดจนถึงขีดจำกัดแล้ว ให้เลิกทำเส้นล่าสุดหรือล้างผืนผ้าใบ';

  @override
  String get mediaVoice => 'เสียง';

  @override
  String get mediaInk => 'ลายมือ';

  @override
  String get mediaRemove => 'ลบไฟล์แนบ';

  @override
  String get mediaRemoveHint => 'โน้ตอื่นจะยังอยู่';

  @override
  String get mediaOpenError => 'เปิดไฟล์แนบไม่ได้ ลองอีกครั้ง';

  @override
  String get mediaMicUsage =>
      'Denoti ใช้ไมโครโฟนเพื่ออัดโน้ตเสียงแนบกับบันทึกประจำวัน การซิงค์เสียงต้องได้รับความยินยอมแยกต่างหาก';

  @override
  String get voicePlaying => 'กำลังเล่น';

  @override
  String get journalPromptTitle => 'เตือนให้เขียนไดอารี';

  @override
  String get journalPromptQuestion => 'ให้เตือนเขียนไดอารีตอนกี่โมง';

  @override
  String get journalPromptBody => 'วันนี้เป็นอย่างไรบ้าง ได้เวลาจดบันทึกแล้ว';

  @override
  String get journalMorning => 'เช้า';

  @override
  String get journalNoon => 'กลางวัน';

  @override
  String get journalEvening => 'ค่ำ';

  @override
  String get journalCustomTime => 'กำหนดเวลาเอง';

  @override
  String get journalWeekdays => 'วันในสัปดาห์';

  @override
  String get journalChooseDay => 'เลือกอย่างน้อยหนึ่งวันในสัปดาห์';

  @override
  String get journalSkipSaved => 'ไม่ต้องเตือนอีกหลังจากบันทึกไดอารีของวันนี้';

  @override
  String get journalSameTime =>
      'หากเวลาตรงกัน คุณจะได้รับการแจ้งเตือนเพียงครั้งเดียว';

  @override
  String get journalCustomHint =>
      'คุณใช้เวลาที่กำหนดเองร่วมกับเวลาเตือนอื่นได้';

  @override
  String get journalChooseTime => 'เลือกชั่วโมงและนาที';

  @override
  String get journalPermissionHint =>
      'อนุญาตให้ Denoti ส่งการแจ้งเตือนเพื่อรับข้อความเตือน';

  @override
  String get journalTimeHint => 'เลือกได้หลายเวลา';

  @override
  String get journalChooseSlot => 'เลือกเวลาเตือน';

  @override
  String get journalSavedToday => 'บันทึกไดอารีของวันนี้แล้ว';

  @override
  String get journalOtherReminders => 'รายการเตือนอื่น ๆ';

  @override
  String get goalsTitle => 'เป้าหมายของฉัน';

  @override
  String get goalNew => 'เป้าหมายใหม่';

  @override
  String get goalCreate => 'สร้างเป้าหมาย';

  @override
  String get goalName => 'ชื่อเป้าหมาย';

  @override
  String get goalArea => 'ด้าน';

  @override
  String get goalRuleTitle => 'วิธีนับวัน';

  @override
  String get goalNoteRule => 'เขียนโน้ตในด้านที่เลือก ระบบนับวันละหนึ่งครั้ง';

  @override
  String get goalWalkRule =>
      'ในด้าน “ออกกำลังกาย” เลือก “เดินเล่น” แล้วระบุระยะเวลา';

  @override
  String get goalNoteDays => 'วันที่จดโน้ต';

  @override
  String get goalWalkFrom => 'เวลาเดินขั้นต่ำ';

  @override
  String get goalPrefs => 'คุณชอบอะไร?';

  @override
  String get goalPark => 'สวนสาธารณะ';

  @override
  String get goalMusic => 'ดนตรี';

  @override
  String get goalFriends => 'เพื่อน';

  @override
  String get goalPrefsHint => 'คำแนะนำจะปรับตามความชอบของคุณ';

  @override
  String get goalRemindDays => 'วันที่ให้เตือน';

  @override
  String get goalRemindHint => 'นับความคืบหน้าได้ทุกวันในสัปดาห์';

  @override
  String get goalAlertBody => 'ได้เวลาก้าวไปอีกขั้นสู่เป้าหมายแล้ว';

  @override
  String get goalEnd => 'สิ้นสุดเป้าหมาย';

  @override
  String get goalEndHint =>
      'การแจ้งเตือนจะหยุดลง ความคืบหน้าของสัปดาห์นี้และสัปดาห์ก่อน ๆ จะยังอยู่ในประวัติ';

  @override
  String get goalEnded => 'สิ้นสุดเป้าหมายแล้ว';

  @override
  String get goalAdded => 'เพิ่มเป้าหมายแล้ว';

  @override
  String get goalThisWeek => 'สัปดาห์นี้';

  @override
  String get goalLastWeek => 'สัปดาห์ที่แล้ว';

  @override
  String get goalEmpty => 'ยังไม่มีเป้าหมายที่กำลังทำอยู่';

  @override
  String get goalEmptyHint =>
      'เลือกด้านที่สนใจแล้วกำหนดว่าอยากใช้เวลากับด้านนี้กี่วันต่อสัปดาห์';

  @override
  String get goalNoAreas =>
      'เพิ่มหรือเปิดใช้ด้านที่ต้องการในการตั้งค่าเพื่อสร้างเป้าหมาย';

  @override
  String get goalIdea => 'ไอเดียสำหรับเป้าหมายใหม่';

  @override
  String get goalWorkHint => 'จดสิ่งที่คุณทำสำเร็จในวันนี้';

  @override
  String get goalParkHint => 'ลองเดินตามเส้นทางที่คุ้นเคยในสวน';

  @override
  String get goalMusicHint => 'เปิดเพลงโปรดขณะเดินเล่น';

  @override
  String get goalFriendsHint => 'ชวนเพื่อนไปเดินเล่นด้วยกัน';

  @override
  String get goalCounted => 'รายการที่นับแล้ว';

  @override
  String get goalNoEntries => 'ยังไม่มีรายการที่นับแล้ว';

  @override
  String get goalReward => 'รางวัลของคุณ';

  @override
  String get goalRewardItems => 'ธีม “รุ่งอรุณ” และเสียง “คลื่นทะเล”';

  @override
  String get goalRewardHint =>
      'บันทึกรางวัลที่ได้จากการทำตามเป้าหมายแล้ว คุณจะเลือกรูปลักษณ์ได้ในภายหลัง';

  @override
  String get goalArchived => 'ข้อมูลของสัปดาห์ก่อน ๆ เปิดดูได้อย่างเดียว';

  @override
  String get goalHistoryEmpty => 'สัปดาห์ที่แล้วไม่มีเป้าหมาย';

  @override
  String get goalInactive => 'ด้านนี้ถูกซ่อน พักการแจ้งเตือนชั่วคราว';

  @override
  String get goalProgressTitle => 'ความคืบหน้าของเป้าหมาย';

  @override
  String get goalOpenEntry => 'เปิดบันทึก';

  @override
  String get goalCountedToday => 'นับของวันนี้แล้ว';

  @override
  String get calendarFirstTitle => 'บันทึกของคุณจะปรากฏที่นี่';

  @override
  String get calendarFirstHint =>
      'เขียนบันทึกแรก แล้วคุณจะค้นหาตามวันที่ได้ในภายหลัง';

  @override
  String get calendarFirstAction => 'เขียนบันทึกแรก';

  @override
  String get calendarNoMatches => 'เดือนนี้ไม่มีบันทึกในด้านที่เลือก';

  @override
  String get calendarClearFilter => 'แสดงทุกด้าน';

  @override
  String get calendarToday => 'ไปที่วันนี้';

  @override
  String get archiveWeek => 'สถิติประจำสัปดาห์';

  @override
  String get archiveWeekEmpty => 'ไม่มีบันทึกในสัปดาห์นี้';

  @override
  String statsRatedOf(String count, String total) {
    return 'วันที่ให้คะแนน · $count จาก $total วัน';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'คุณให้ 4 หรือ 5 คะแนนใน $count จาก $total วัน';
  }

  @override
  String get statsViewEntries => 'ดูบันทึกทั้งหมด';

  @override
  String get statsBestMonth => 'เดือนที่ดีที่สุด';

  @override
  String get statsStreak => 'บันทึกต่อเนื่องนานที่สุด (วัน)';

  @override
  String get statsUnrated => 'บันทึกที่ไม่ได้ให้คะแนน';

  @override
  String get statsRatings => 'จำนวนครั้งที่ให้คะแนน';

  @override
  String get statsPrevious => 'ช่วงเวลาก่อนหน้า';

  @override
  String get statsNext => 'ช่วงเวลาถัดไป';

  @override
  String get statsCurrent => 'ช่วงเวลาปัจจุบัน';

  @override
  String get statsPeriod => 'ช่วงเวลาสรุปผล';

  @override
  String statsThrough(String date) {
    return 'ถึงวันที่ $date';
  }

  @override
  String get statsYearEmpty => 'ไม่มีบันทึกในปีนี้';

  @override
  String get statsSample => 'ตัวอย่าง · สรุปรายสัปดาห์';

  @override
  String get statsStart => 'อะไรทำให้คุณอารมณ์ดีขึ้น?';

  @override
  String get statsHint =>
      'ให้คะแนนแต่ละวันและจดสิ่งที่ทำไว้ ผ่านไปไม่กี่วันคุณจะเห็นว่าช่วงไหนที่รู้สึกดีขึ้น';

  @override
  String get statsChange => 'เทียบกับวันเดียวกันของสัปดาห์ก่อน';

  @override
  String get statsInsight => 'สัปดาห์นี้โดยสรุป';

  @override
  String statsPeak(String score) {
    return 'คะแนนอารมณ์สูงสุด · $score จาก 5';
  }

  @override
  String get statsNoRatings => 'ให้คะแนนอารมณ์เพื่อดูค่าเฉลี่ย';

  @override
  String get statsFieldSummary => 'ช่องข้อมูลเพิ่มเติม';

  @override
  String get statsAverage => 'ค่าเฉลี่ย';

  @override
  String get statsWalks => 'จำนวนครั้งที่เดินเล่น';

  @override
  String get statsWalkTime => 'เวลาเดินเล่นรวม';

  @override
  String get statsTimedWalks => 'จำนวนครั้งที่ระบุเวลาเดินเล่น';

  @override
  String get statsScaleNote => 'เปรียบเทียบเฉพาะคะแนนที่ใช้เกณฑ์เดียวกัน';

  @override
  String get statsNoAreaScore => 'ยังไม่มีคะแนนสำหรับด้านนี้ในช่วงเวลานี้';

  @override
  String get statsRelated => 'บันทึกที่เกี่ยวข้อง';

  @override
  String get statsWalkMood => 'การเดินเล่นกับอารมณ์';

  @override
  String get statsWithWalk => 'ทำเครื่องหมายว่าเดินเล่น';

  @override
  String get statsNoWalkMark => 'ไม่ได้ทำเครื่องหมายว่าเดินเล่น';

  @override
  String get statsWalkMissing =>
      'หากต้องการเปรียบเทียบ ให้คะแนนอารมณ์ทั้งวันที่ทำเครื่องหมายว่าเดินเล่นและวันที่ไม่ได้ทำเครื่องหมาย';

  @override
  String get statsWalkCaution =>
      'ข้อมูลเพียงสัปดาห์เดียวยังไม่พอให้สรุปได้ คุณอาจไปเดินเล่นในวันที่ไม่ได้ทำเครื่องหมายด้วย';

  @override
  String get statsLocalTip => 'อิงจากบันทึกของคุณ · ประมวลผลบนอุปกรณ์นี้';

  @override
  String statsWalkIdea(String minutes) {
    return 'ลองไปเดินเล่นสัก $minutes นาทีไหม แล้วค่อยให้คะแนนอารมณ์หลังเดินเล่น';
  }

  @override
  String get statsWalkPlan => 'ดูแผนการเดินเล่น';

  @override
  String get statsCreateWalk => 'วางแผนเดินเล่น';

  @override
  String get statsEnableSport =>
      'เปิดใช้ด้าน “ออกกำลังกาย” เพื่อวางแผนเดินเล่น';

  @override
  String get statsWalkDiff => 'ผลต่างของคะแนนอารมณ์เฉลี่ย';

  @override
  String get statsRatedDays => 'วันที่ให้คะแนน';

  @override
  String get statsWalkDays => 'วันที่ทำเครื่องหมายว่าเดินเล่น';

  @override
  String get statsLowest => 'คะแนนอารมณ์ต่ำสุด';

  @override
  String get planWhenAlert => 'เตือนเมื่อไหร่';

  @override
  String get planAlertPast => 'เลยเวลาแจ้งเตือนแล้ว';

  @override
  String get planAlertMissing =>
      'วันนั้นมีการปรับนาฬิกาไปข้างหน้า จึงไม่มีเวลานี้';

  @override
  String get planAlertNone => 'ไม่มีการแจ้งเตือนครั้งถัดไปสำหรับงานนี้';

  @override
  String get planAlertSkip => 'บันทึกโดยไม่แจ้งเตือนไหม?';

  @override
  String get planAlertLater => 'จะตั้งเวลาเฉพาะการแจ้งเตือนที่ยังไม่ถึงเวลา';

  @override
  String get planAlertFull =>
      'คิวการแจ้งเตือนเต็มแล้ว เปิด Denoti เมื่อใกล้ถึงวันทำงานนี้เพื่ออัปเดตตารางเวลา';

  @override
  String get planSaved => 'บันทึกงานแล้ว';

  @override
  String get planAlertScheduled => 'ตั้งเวลาแจ้งเตือนแล้ว';

  @override
  String get planAlertNotSet => 'ไม่ได้ตั้งเวลาแจ้งเตือน';

  @override
  String planMinutesBefore(String minutes) {
    return 'ก่อน $minutes นาที';
  }

  @override
  String get planHourBefore => 'ก่อน 1 ชั่วโมง';

  @override
  String get repeatReminderMonth =>
      'หากเดือนใดไม่มีวันที่เลือก ระบบจะเตือนในวันสุดท้ายของเดือนนั้น ครั้งถัดไปจะเป็นไปตามตารางเวลาเดิม';

  @override
  String get repeatAlarmMonth =>
      'หากเดือนใดไม่มีวันที่เลือก นาฬิกาปลุกจะดังในวันสุดท้ายของเดือนนั้น ครั้งถัดไปจะเป็นไปตามตารางเวลาเดิม';

  @override
  String get repeatTaskCount =>
      'งานที่กำหนดไว้แต่ละงานจะนับเป็นหนึ่งครั้ง แม้คุณจะข้ามงานนั้น';

  @override
  String get repeatReminderCount =>
      'เวลาเตือนแต่ละเวลาจะนับแยกกัน การหยุดชั่วคราวจะไม่ขยายระยะเวลาของตาราง';

  @override
  String get repeatAlarmCount =>
      'การปลุกแต่ละครั้งที่กำหนดไว้จะนับเป็นหนึ่งครั้ง การเลื่อนปลุกจะไม่เพิ่มจำนวนครั้งที่ทำซ้ำ';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'วันละ $times ครั้ง · รวม $days วัน';
  }

  @override
  String get repeatLastAlert => 'การแจ้งเตือนครั้งสุดท้าย';

  @override
  String get repeatLastAlarm => 'การปลุกครั้งสุดท้าย';

  @override
  String get soundRemoveFailed => 'ลบเสียงไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get soundFromArea => 'เสียงประจำด้าน';

  @override
  String get soundFromGroup => 'เสียงกลุ่ม';

  @override
  String get soundForReminder => 'รายการเตือนนี้';

  @override
  String get scheduleStartHint => 'ตารางเวลาเริ่มในวันที่เลือก';

  @override
  String get scheduleEndTitle => 'วันที่สิ้นสุด';

  @override
  String get scheduleEndHint => 'วันที่เลือกจะรวมอยู่ในตารางเวลานี้ด้วย';

  @override
  String get scheduleChooseEnd => 'เลือกวันที่';

  @override
  String scheduleTaskAt(String time) {
    return 'งานเวลา $time';
  }

  @override
  String get scheduleStartInvalid =>
      'เลือกวันที่เริ่มให้ตรงกับหรือก่อนวันสุดท้าย';

  @override
  String get notesAllTab => 'ทั้งหมด';

  @override
  String get notesFolders => 'โฟลเดอร์';

  @override
  String get notesFolder => 'โฟลเดอร์';

  @override
  String get notesFolderName => 'ชื่อโฟลเดอร์';

  @override
  String get notesUnfiled => 'ไม่มีโฟลเดอร์';

  @override
  String get notesMyFolders => 'โฟลเดอร์ของฉัน';

  @override
  String get notesByDate => 'ตามวันที่';

  @override
  String get notesNewFolder => 'โฟลเดอร์ใหม่';

  @override
  String get notesEditFolder => 'แก้ไขโฟลเดอร์';

  @override
  String get notesFolderColor => 'สีโฟลเดอร์';

  @override
  String get notesMoveFolder => 'ย้ายโฟลเดอร์';

  @override
  String get notesMove => 'ย้ายไปยังโฟลเดอร์';

  @override
  String get notesDeleteFolder => 'ลบโฟลเดอร์ไหม';

  @override
  String get notesDeleteFolderHint =>
      'โน้ตจะย้ายไปที่ไม่มีโฟลเดอร์ ส่วนโฟลเดอร์ย่อยจะเลื่อนขึ้นหนึ่งระดับ';

  @override
  String get notesSorting => 'การจัดเรียง';

  @override
  String get notesSortName => 'ตามชื่อ';

  @override
  String get notesSortChanged => 'แก้ไขล่าสุด';

  @override
  String get notesSortNew => 'ใหม่สุดก่อน';

  @override
  String get notesSortOld => 'เก่าสุดก่อน';

  @override
  String get notesSortManual => 'ลำดับกำหนดเอง';

  @override
  String get notesFolderSearch => 'ค้นหาโฟลเดอร์';

  @override
  String get notesEmptyFolder => 'โฟลเดอร์ว่าง';

  @override
  String get notesSubfolders => 'โฟลเดอร์ย่อย';

  @override
  String get notesLinkDay => 'เชื่อมกับวัน';

  @override
  String get notesCreate => 'สร้างโน้ต';

  @override
  String get notesEmptyTitle => 'จดความคิดแรกของคุณ';

  @override
  String get notesEmptyBody => 'เริ่มต้นด้วยข้อความสั้น ๆ';

  @override
  String get notesSearch => 'ค้นหาในโน้ต';

  @override
  String get notesPinned => 'ปักหมุดไว้';

  @override
  String get notesRecent => 'ล่าสุด';

  @override
  String get notesResults => 'ผลการค้นหา';

  @override
  String get notesNoResults => 'ไม่พบโน้ต';

  @override
  String get notesClearSearch => 'ล้างการค้นหา';

  @override
  String get notesTitle => 'ชื่อเรื่อง';

  @override
  String get notesBody => 'เขียนสิ่งที่คุณกำลังคิด…';

  @override
  String get notesSaving => 'กำลังบันทึก…';

  @override
  String get notesSaveError => 'บันทึกโน้ตไม่ได้ ข้อความยังอยู่ในหน้าแก้ไข';

  @override
  String get notesPin => 'ปักหมุดโน้ต';

  @override
  String get notesUnpin => 'เลิกปักหมุดโน้ต';

  @override
  String get notesDelete => 'ลบโน้ต';

  @override
  String get notesDeleteTitle => 'ลบโน้ตนี้ไหม';

  @override
  String get notesDeleteBody =>
      'โน้ตและลิงก์ของโน้ตจะถูกลบ ไดอารีและงานของคุณจะไม่เปลี่ยนแปลง';

  @override
  String get notesActionError => 'อัปเดตโน้ตไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get notesEmptyError => 'เพิ่มชื่อเรื่องหรือข้อความเพื่อบันทึกโน้ต';

  @override
  String get notesEdit => 'แก้ไขโน้ต';

  @override
  String get noteLink => 'เชื่อมโยง';

  @override
  String get noteLinkTitle => 'เชื่อมโยงโน้ต';

  @override
  String get noteLinkHint => 'เชื่อมโยงหลายรายการได้';

  @override
  String get noteUnlink => 'ยกเลิกการเชื่อมโยง';

  @override
  String get noteLinkTask => 'เลือกงาน';

  @override
  String get noteLinkArea => 'เลือกด้านของชีวิต';

  @override
  String get noteLinkDay => 'เลือกวัน';

  @override
  String get noteLinkSeries => 'ทั้งชุด';

  @override
  String get noteLinkOnce => 'เฉพาะครั้งนี้';

  @override
  String get noteLinkDayHint =>
      'การเชื่อมโยงกับวันจะไม่เปลี่ยนคะแนนหรือสถิติของวันนั้น';

  @override
  String get noteLinkNoResults => 'ไม่พบผลลัพธ์';

  @override
  String get notesForDay => 'โน้ตของวันที่เลือก';

  @override
  String get notesAll => 'โน้ตทั้งหมด';

  @override
  String get notesLinkExisting => 'เชื่อมโยงโน้ตที่มีอยู่';

  @override
  String get notesNoneForDay => 'ยังไม่มีโน้ตสำหรับวันที่เลือก';

  @override
  String get notesLinkEmpty => 'ไม่มีโน้ตอื่นให้เชื่อมโยง';

  @override
  String get notesUnlinkDayHint =>
      'โน้ตจะยังอยู่ในรายการและยังคงเชื่อมโยงกับรายการอื่น';

  @override
  String get notesForDayFilter => 'วันที่เลือก';

  @override
  String get notesForArea => 'โน้ตของด้านนี้';

  @override
  String get notesAllInArea => 'ทั้งหมดในด้านนี้';

  @override
  String notesOnDate(String date) {
    return 'วันที่ $date';
  }

  @override
  String get notesNoneForArea => 'ยังไม่มีโน้ตในด้านนี้';

  @override
  String get notesNoneForAreaDay => 'ไม่มีโน้ตในด้านนี้สำหรับวันที่เลือก';

  @override
  String get notesUnlinkAreaHint => 'โน้ตและการเชื่อมโยงอื่น ๆ จะยังอยู่';

  @override
  String get notesInactiveArea =>
      'ด้านนี้ถูกซ่อนหรือลบแล้ว หากต้องการเชื่อมโยงโน้ต ให้กู้คืนด้านนี้ใน “วันของฉัน”';

  @override
  String get notesCreateHere => 'สร้างที่นี่';

  @override
  String get notesNoActiveAreas =>
      'เพิ่มด้านของชีวิตใน “รายวัน” เพื่อเชื่อมโยงโน้ต';

  @override
  String get notesLinkAreaDay => 'โน้ตจะเชื่อมโยงกับทั้งด้านนี้และวันที่เลือก';

  @override
  String get notesForTask => 'โน้ตของงาน';

  @override
  String get notesThisOccurrence => 'ครั้งนี้';

  @override
  String get notesNoneForTask => 'งานนี้ยังไม่มีโน้ต';

  @override
  String get notesNoneForOccurrence => 'ยังไม่มีโน้ตสำหรับครั้งนี้';

  @override
  String get notesNoneForSeries => 'ยังไม่มีโน้ตที่เชื่อมโยงกับงานทั้งชุด';

  @override
  String get notesUnlinkTaskHint => 'โน้ตและการเชื่อมโยงอื่น ๆ จะยังอยู่';

  @override
  String get notesUnlinkSeriesHint =>
      'โน้ตนี้จะไม่ใช้ร่วมกันทั้งชุดอีกต่อไป การเชื่อมโยงกับงานแต่ละครั้งจะยังอยู่';

  @override
  String get notesAttachSeriesHint => 'จะดูโน้ตนี้ได้ทุกครั้งที่งานนี้เกิดซ้ำ';

  @override
  String get notesAttachOccurrenceHint =>
      'โน้ตจะเชื่อมโยงกับงานครั้งนี้เท่านั้น';

  @override
  String get notesTaskUnavailable => 'งานครั้งนี้ไม่พร้อมใช้งานแล้ว';

  @override
  String get notesTaskCalendarHint => 'เลือกวันที่กำหนดไว้สำหรับงานนี้';

  @override
  String get notesTextMode => 'ข้อความ';

  @override
  String get notesReadMode => 'อ่าน';

  @override
  String get notesFormatting => 'การจัดรูปแบบ';

  @override
  String get notesPlain => 'ไม่จัดรูปแบบ';

  @override
  String get notesHeading => 'หัวเรื่อง';

  @override
  String get notesBold => 'ตัวหนา';

  @override
  String get notesItalic => 'ตัวเอียง';

  @override
  String get notesBullets => 'รายการหัวข้อย่อย';

  @override
  String get notesNumbered => 'รายการลำดับเลข';

  @override
  String get notesChecklist => 'เช็กลิสต์';

  @override
  String get notesQuote => 'ข้อความอ้างอิง';

  @override
  String get notesCode => 'โค้ด';

  @override
  String get notesStrike => 'ขีดทับ';

  @override
  String get notesLargerText => 'ขยายข้อความ';

  @override
  String get notesNormalText => 'ขนาดข้อความปกติ';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done จาก $total';
  }

  @override
  String get notesUndo => 'เลิกทำ';

  @override
  String get notesRedo => 'ทำซ้ำ';

  @override
  String get notesImportFile => 'นำเข้า .md';

  @override
  String get notesExportFile => 'บันทึกเป็น .md';

  @override
  String get notesFilePreview => 'อ่านอย่างเดียว';

  @override
  String get notesFileCopyHint =>
      'Denoti จะเพิ่มสำเนาโดยไม่เปลี่ยนแปลงไฟล์ต้นฉบับ';

  @override
  String get notesFileAdd => 'เพิ่มลงในโน้ต';

  @override
  String get notesFileInvalid =>
      'เลือกไฟล์ข้อความ .md หรือ .markdown ที่เข้ารหัสแบบ UTF-8';

  @override
  String get notesFileTooLarge => 'เลือกไฟล์ขนาดไม่เกิน 2 MB';

  @override
  String get notesFileEmpty => 'ไม่มีข้อความในไฟล์';

  @override
  String get notesFileReadError => 'อ่านไฟล์ไม่ได้';

  @override
  String get notesFileChooseAnother => 'เลือกไฟล์อื่น';

  @override
  String get notesFileWriteError =>
      'บันทึกไฟล์ไม่ได้ เลือกตำแหน่งอื่นหรือลองอีกครั้ง';

  @override
  String get notesFileSaved => 'บันทึกไฟล์แล้ว';

  @override
  String get notesFileExportTitle => 'บันทึกเป็นไฟล์';

  @override
  String get notesFileExportHint =>
      'ไฟล์จะมีเฉพาะชื่อเรื่องและข้อความ การเชื่อมโยงจะยังอยู่ใน Denoti รหัสผ่านของแอปจะไม่ป้องกันไฟล์นี้';

  @override
  String get notesFileBack => 'กลับไปที่โน้ต';

  @override
  String get notesFileName => 'ชื่อไฟล์';

  @override
  String get notesFileDuplicate =>
      'มีโน้ตนี้อยู่แล้ว หากดำเนินการต่อ ระบบจะสร้างสำเนาอีกหนึ่งชุด';

  @override
  String get notesFileUnsupported => 'อุปกรณ์นี้ไม่รองรับการเลือกไฟล์';

  @override
  String get hideKeyboard => 'ซ่อนแป้นพิมพ์';

  @override
  String get localDevice => 'เก็บบันทึกไว้ในอุปกรณ์นี้เท่านั้น';

  @override
  String get settingsDevice => 'ในอุปกรณ์นี้';

  @override
  String get storagePrivacy =>
      'บันทึกจะอยู่ในอุปกรณ์นี้ เมื่อคุณอนุญาต Denoti จะซิงค์การเปลี่ยนแปลงระหว่างอุปกรณ์ที่ยืนยันแล้วโดยใช้การเข้ารหัสจากต้นทางถึงปลายทาง เซิร์ฟเวอร์จะลบการเปลี่ยนแปลงเมื่อได้รับการยืนยันว่าบันทึกแล้ว หรืออย่างช้าภายใน 30 วัน';

  @override
  String get welcomeTasksDetail => 'งานที่ทำครั้งเดียวและงานที่ทำซ้ำ';

  @override
  String get subtaskList => 'งานย่อย';

  @override
  String get subtaskAdd => 'เพิ่มงานย่อย';

  @override
  String get subtaskEdit => 'แก้ไขงานย่อย';

  @override
  String get subtaskDetails => 'คำอธิบาย';

  @override
  String get subtaskClose => 'ทำเครื่องหมายว่าเสร็จแล้ว';

  @override
  String get subtaskRemoved => 'งานย่อยเสร็จแล้ว';

  @override
  String get areaCloseToday => 'ทำเครื่องหมายว่าเสร็จในวันนี้';

  @override
  String get areaReopenToday => 'นำเครื่องหมายเสร็จออก';

  @override
  String get areaClosedToday => 'ทำเครื่องหมายว่าเสร็จแล้ว';

  @override
  String get areaUndo => 'เลิกทำ';

  @override
  String get timerNotifications => 'การแจ้งเตือนตัวจับเวลา';

  @override
  String get timerLockScreen => 'แสดงบนหน้าจอล็อค';

  @override
  String get timerLockDenied =>
      'อนุญาตให้ Denoti แสดงกิจกรรมสดในการตั้งค่า iPhone';

  @override
  String get timerLockFailed => 'ไม่สามารถแสดงตัวจับเวลาบนหน้าจอล็อคได้';

  @override
  String get timerNextTask => 'งานถัดไป';

  @override
  String get timerPause => 'หยุดพัก';

  @override
  String get timerResume => 'จับเวลาต่อ';

  @override
  String get timerEndedBody => 'หมดเวลาแล้ว ตรวจสอบตัวจับเวลาใน Denoti';

  @override
  String get buildLabel => 'บิลด์';

  @override
  String get workTimer => 'ตัวจับเวลา';

  @override
  String get workEndTime => 'เวลาสิ้นสุด';

  @override
  String get workTimerReset => 'รีเซ็ตตัวจับเวลา';

  @override
  String get workTimerResetHint => 'ตัวจับเวลาและเวลาสะสมจะถูกรีเซ็ต';

  @override
  String get workTimerExpired => 'หมดเวลาแล้ว';

  @override
  String get workTimerAlert => 'แจ้งเตือนเมื่อหมดเวลา';

  @override
  String get workTimerRunning => 'กำลังจับเวลา';

  @override
  String get subtaskClearConfirm =>
      'ทำเครื่องหมายว่างานเสร็จแล้วและเก็บงานย่อยไว้ไหม';

  @override
  String get workScheduleConfirm =>
      'การเปลี่ยนกำหนดการจะลบงานที่ทำซ้ำบางครั้งพร้อมตัวจับเวลาและงานย่อยที่เกี่ยวข้อง ต้องการบันทึกการเปลี่ยนแปลงไหม';

  @override
  String get healthIntegrations => 'การเชื่อมต่อ';

  @override
  String get healthAutoImport => 'เพิ่มลงในบันทึกโดยอัตโนมัติ';

  @override
  String get healthAutoHint =>
      'ระยะเวลาการนอนหลับ รวมถึงประเภทและระยะเวลาของการออกกำลังกายแต่ละครั้งจะอัปเดตโดยอัตโนมัติ รวมถึงข้อมูลของวันก่อน ๆ ด้วย หากเปิดการซิงค์ ข้อมูลนี้จะส่งไปยังอุปกรณ์ที่เชื่อถือได้ของคุณ';

  @override
  String get healthAutoRemove =>
      'ลบยอดรวมอัตโนมัติของหมวดหมู่ที่ปิดออกจากบันทึกและอุปกรณ์ที่ซิงค์ไว้หรือไม่ รายการที่กรอกเองจะยังคงอยู่';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'การออกกำลังกาย';

  @override
  String get healthHint =>
      'ดูตัวอย่างข้อมูลที่เลือกบน iPhone เครื่องนี้ Denoti จะไม่บันทึกข้อมูลลงในบันทึกประจำวันของคุณหรือส่งไปยังเซิร์ฟเวอร์';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'ในแอปสุขภาพ ไปที่โปรไฟล์ → แอปและบริการ → Connect แล้วอนุญาตให้บันทึกข้อมูลการนอนและการออกกำลังกาย เปิด Garmin Connect ค้างไว้ขณะซิงค์นาฬิกา ใน Denoti ให้อนุญาตให้อ่านข้อมูลที่เลือก';

  @override
  String get healthSourceReview =>
      'กลับไปที่ Denoti หน้าตัวอย่างที่เปิดไว้จะอัปเดตโดยอัตโนมัติ หากมีการออกกำลังกายเดียวกันจากสองแหล่ง ให้เพิ่มเพียงครั้งเดียว';

  @override
  String get healthSources => 'แหล่งข้อมูล';

  @override
  String get healthSourceSetup => 'วิธีเชื่อมต่อแอป';

  @override
  String get healthStravaGuide =>
      'ใน Strava ไปที่ คุณ → การตั้งค่า → จัดการแอปและอุปกรณ์ → Health แตะ “+” → “Connect” แล้วอนุญาตให้บันทึกข้อมูลการออกกำลังกายและเปิด “Send to Health”';

  @override
  String get healthPolarGuide =>
      'ใน Polar Flow ไปที่ เพิ่มเติม → การตั้งค่าทั่วไป แล้วเปิด Apple Health อนุญาตให้บันทึกข้อมูลการนอนและการออกกำลังกาย หากไม่เห็นข้อมูล ให้แตะ “ซิงค์ตอนนี้”';

  @override
  String get healthOuraGuide =>
      'ในเมนู Oura ไปที่ การตั้งค่า → การแชร์ข้อมูล → Apple Health แล้วเปิด “Connect to Health” อนุญาตให้บันทึกข้อมูลการออกกำลังกายและการนอน รวมถึงระยะการนอนหลับ Gen3 และรุ่นใหม่กว่าต้องมีสมาชิกภาพ Oura ที่ยังใช้งานอยู่';

  @override
  String get healthSleepStages => 'ระยะการนอนหลับ';

  @override
  String get healthSleepCore => 'หลับตื้น';

  @override
  String get healthSleepDeep => 'หลับลึก';

  @override
  String get healthSleepREM => 'หลับระยะ REM';

  @override
  String get healthSleepUnspecified => 'ไม่ระบุระยะ';

  @override
  String get healthAllSources => 'ทุกแหล่งข้อมูล';

  @override
  String get healthWorkoutDuplicate =>
      'หลายแหล่งอาจบันทึกการออกกำลังกายครั้งเดียวกัน เลือกรายการที่ต้องการเพิ่ม';

  @override
  String get healthRead => 'ขอสิทธิ์เข้าถึงและดูตัวอย่าง';

  @override
  String get healthUnavailable => 'Apple Health ไม่พร้อมใช้งานบนอุปกรณ์นี้';

  @override
  String get healthEmpty => 'ไม่มีบันทึกที่แสดงได้';

  @override
  String get healthHelp =>
      'ตรวจสอบสิทธิ์การเข้าถึงของ Denoti ในแอปสุขภาพ → โปรไฟล์ → แอป คุณยังป้อนข้อมูลด้วยตนเองได้';

  @override
  String get healthError => 'อ่านข้อมูลไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get healthCancelled => 'ยกเลิกคำขอแล้ว';

  @override
  String get healthSleepWindow =>
      'ระบบนับการนอนตอนกลางคืนตามวันที่ตื่น คุณเพิ่มการงีบระหว่างวันแยกได้';

  @override
  String get healthOverlap =>
      'การออกกำลังกายที่มีช่วงเวลาทับซ้อนกันจะไม่นับรวมในยอดรวม';

  @override
  String get healthWalking => 'เดิน';

  @override
  String get healthRunning => 'วิ่ง';

  @override
  String get healthCycling => 'ปั่นจักรยาน';

  @override
  String get healthSwimming => 'ว่ายน้ำ';

  @override
  String get healthOtherWorkout => 'การออกกำลังกายอื่นๆ';

  @override
  String get healthTotal => 'รวม';

  @override
  String get healthPreview => 'ดูตัวอย่าง';

  @override
  String get healthKm => 'กม.';

  @override
  String get healthStrength => 'ฝึกความแข็งแรง';

  @override
  String get healthHiking => 'เดินป่า';

  @override
  String get healthYoga => 'โยคะ';

  @override
  String get healthHiit => 'ออกกำลังกายแบบหนักสลับพัก';

  @override
  String get healthElliptical => 'เครื่องเดินวงรี';

  @override
  String get healthRowing => 'พายเรือ';

  @override
  String get healthPilates => 'พิลาทิส';

  @override
  String get healthAdd => 'เพิ่มในวันที่เลือก';

  @override
  String get healthSkip => 'ข้าม';

  @override
  String get healthAdded => 'เพิ่มในวันที่เลือกแล้ว';

  @override
  String get healthSkipped => 'ข้ามแล้ว';

  @override
  String get healthKeep => 'เก็บรายการที่ป้อนเอง';

  @override
  String get healthSeparate => 'นับแยก';

  @override
  String get healthConflict => 'นับไปแล้วใช่ไหม';

  @override
  String get healthConflictHint =>
      'หากเป็นการออกกำลังกายคนละครั้ง ให้นับแยกกัน รายการและตัวจับเวลาของคุณจะไม่เปลี่ยนแปลง';

  @override
  String get healthManual => 'รายการที่ป้อนเอง';

  @override
  String get healthReplace => 'แทนที่การออกกำลังกายที่มีเวลาซ้อนกันไหม';

  @override
  String get healthReplaceHint => 'จะนับเฉพาะการออกกำลังกายที่เลือกในยอดรวม';

  @override
  String get healthShowSport => 'แสดง “การออกกำลังกาย” ใน “วันของฉัน”';

  @override
  String get healthClear => 'ล้างตัวเลือกการออกกำลังกาย';

  @override
  String get healthClearHint =>
      'ลบตัวเลือกทั้งหมดที่บันทึกไว้สำหรับบันทึกประจำวันนี้บน iPhone เครื่องนี้ไหม ข้อมูลในแอปสุขภาพและรายการที่ป้อนเองจะไม่เปลี่ยนแปลง';

  @override
  String get healthMissing =>
      'การออกกำลังกายบางรายการที่ยืนยันแล้วไม่พร้อมใช้งาน ตรวจสอบบันทึกและสิทธิ์การเข้าถึงในแอปสุขภาพ';

  @override
  String get healthClearDay => 'ล้างตัวเลือกของวันที่เลือก';

  @override
  String get healthClearDayHint =>
      'ล้างตัวเลือกการออกกำลังกายของวันที่เลือกบน iPhone เครื่องนี้ไหม รายการที่ป้อนเองและข้อมูลในแอปสุขภาพจะไม่เปลี่ยนแปลง';

  @override
  String get healthWorkoutHint =>
      'ใน iPhone เครื่องนี้ เฉพาะรายการที่ยืนยันแล้วจะแสดงใน “การออกกำลังกาย” ระบบจะไม่ส่งข้อมูลสุขภาพของคุณไปยังเซิร์ฟเวอร์โดยเด็ดขาด';

  @override
  String get healthFrom => 'จากแอปสุขภาพของ Apple';

  @override
  String get healthReview => 'ตรวจสอบการออกกำลังกาย';

  @override
  String get healthNight => 'การนอนตอนกลางคืน';

  @override
  String get healthNap => 'การงีบระหว่างวัน';

  @override
  String get healthReviewSleep => 'ตรวจสอบการนอน';

  @override
  String get healthSleepHint =>
      'ใน iPhone เครื่องนี้ “การนอน” จะแสดงเฉพาะรายการที่ยืนยันแล้ว ข้อมูลจะอยู่ในอุปกรณ์เครื่องนี้เท่านั้น';

  @override
  String get healthSleepManual =>
      'มีรายการที่ป้อนเองอยู่แล้ว คุณเก็บรายการนั้นไว้หรือแสดงการนอนจากแอปสุขภาพแยกได้ ระบบจะไม่นับเวลาซ้ำ';

  @override
  String get healthSleepSeparate => 'แสดงแยกกัน';

  @override
  String get healthSleepOverlap => 'เลือกแหล่งข้อมูลเดียวสำหรับการนอนแต่ละช่วง';

  @override
  String get healthSleepReplace =>
      'เปลี่ยนแหล่งข้อมูลที่เลือกไว้สำหรับการนอนช่วงนี้ไหม';

  @override
  String get healthShowSleep => 'แสดง “การนอน” ใน “วันของฉัน”';

  @override
  String get healthSleepMissing =>
      'บันทึกการนอนบางรายการไม่พร้อมใช้งาน ตรวจสอบบันทึกและสิทธิ์การเข้าถึงในแอปสุขภาพ';

  @override
  String get healthClearSleep => 'ล้างตัวเลือกการนอน';

  @override
  String get healthClearSleepDay => 'ล้างตัวเลือกการนอนของวันที่เลือก';

  @override
  String get healthClearSleepHint =>
      'ล้างตัวเลือกการนอนของบันทึกประจำวันนี้บน iPhone เครื่องนี้ไหม รายการที่ป้อนเองและข้อมูลในแอปสุขภาพจะไม่เปลี่ยนแปลง';

  @override
  String get healthClearSleepDayHint =>
      'ล้างตัวเลือกการนอนของวันที่เลือกไหม รายการที่ป้อนเองและข้อมูลในแอปสุขภาพจะไม่เปลี่ยนแปลง';

  @override
  String get healthAsNap => 'ระบุว่าเป็นการงีบระหว่างวัน';

  @override
  String get healthAsNight => 'ระบุว่าเป็นการนอนตอนกลางคืน';
}
