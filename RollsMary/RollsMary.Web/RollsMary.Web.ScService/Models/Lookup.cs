using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace SCService.Models
{
    public class Lookup
    { 
        public const string RollsMaryNoResponse = "50";
        public const string RequestException = "40";
        public const string RecordAlreadyExist = "30";
        public const string RequestSuccess = "20";

        //“zh-TW”,”zh-CN”,”en-US”,” th-TH”,” ko-KR”,” ja-JP” , 繁,簡,英,泰,韓,日

        public const string t_lang = "zh-TW";
        public const string c_lang = "zh-CN";
        public const string e_lang = "en-US";
        public const string j_lang = "ja-JP";
        public const string k_lang = "ko-KR";
        public const string h_lang = "th-TH";

        public const string t_msg = "短訊序號:-";
        public const string c_msg = "短讯序号:-";
        public const string e_msg = "SMS serial No.:-";
        public const string j_msg = "SMS番号：-";
        public const string k_msg = "SMS 번호:-";
        public const string h_msg = "หมายเลข SMS :-";

        public const string t_confirm = "確定";
        public const string c_confirm = "确定";
        public const string e_confirm = "Confirm";
        public const string j_confirm = "確定";
        public const string k_confirm = "확인";
        public const string h_confirm = "ยืนยัน";

        public const string t_title = "轉賬"; 
        public const string c_title = "转账";
        public const string e_title = "Transfer";
        public const string j_title = "振替";
        public const string k_title = "이체";
        public const string h_title = "โอนเงิน";

        public const string t_subtitle = "請輸入密碼中的";
        public const string c_subtitle = "请输入密码中的";
        public const string e_subtitle = "Please enter the";
        public const string j_subtitle = "パスワードの";
        public const string k_subtitle = "암호 중의";
        public const string h_subtitle = "โปรดพิมพ์รหัสผ่านของ";

        public const string t_subtitle1 = "動態密碼:";
        public const string c_subtitle1 = "动态密码:";
        public const string e_subtitle1 = "Dynamic Password:";
        public const string j_subtitle1 = "ワンタイムパスワード：";
        public const string k_subtitle1 = "동태 암호：";
        public const string h_subtitle1 = "รหัสผ่านแบบไดนามิก";

        public const string t_apps_transaction = "Apps交易";
        public const string c_apps_transaction = "Apps交易";
        public const string e_apps_transaction = "Apps transaction";
        public const string j_apps_transaction = "アプリ取引";
        public const string k_apps_transaction = "Apps 거래";
        public const string h_apps_transaction = "การทำธุรกรรมบน Apps";

        //alert View title
        public const string t_av_title = "轉賬失敗"; 
        public const string c_av_title = "转账失败";
        public const string e_av_title = "Failed to transfer";
        public const string j_av_title = "振替失敗";
        public const string k_av_title = "계좌이체 실패";
        public const string h_av_title = "โอนเงินไม่สำเร็จ";

        public const string t_av_title1 = "提示";
        public const string c_av_title1 = "提示";
        public const string e_av_title1 = "Reminder";
        public const string j_av_title1 = "メッセージ";
        public const string k_av_title1 = "팁";
        public const string h_av_title1 = "เตือน";

        //alert View content
        public const string t_10000026 = "10000026 結存不足";
        public const string c_10000026 = "10000026 结存不足";
        public const string e_10000026 = "10000026 Insufficient balance";
        public const string j_10000026 = "10000026 残高不足";
        public const string k_10000026 = "10000026 잔액 부족";
        public const string h_10000026 = "10000026 เงินในบัญชีไม่พอ";

        public const string t_10000027 = "10000027 全球結存不足";
        public const string c_10000027 = "10000027 全球结存不足";
        public const string e_10000027 = "10000027 Insufficient global balance";
        public const string j_10000027 = "10000027 グローバル残高不足";
        public const string k_10000027 = "10000027 글로벌 잔액 부족";
        public const string h_10000027 = "10000027 เงินในบัญชีโกลบอลไม่พอ";

        public const string t_10005002 = "10005002 超出每天交易限額";
        public const string c_10005002 = "10005002 超出每天交易限额";
        public const string e_10005002 = "10005002 Exceeded the daily transaction limit";
        public const string j_10005002 = "10005002 1日の取引限度額超過";
        public const string k_10005002 = "10005002 1일 거래 한도 초과";
        public const string h_10005002 = "10005002 เกินจำนวนยอดเงินธุรกรรมในแต่ละวัน";

        public const string t_10005003 = "10005003 結存不足";
        public const string c_10005003 = "10005003 结存不足";
        public const string e_10005003 = "10005003 Insufficient balance";
        public const string j_10005003 = "10005003 残高不足";
        public const string k_10005003 = "10005003 잔액 부족";
        public const string h_10005003 = "10005003 เงินในบัญชีไม่พอ";

        public const string t_20000010 = "20000010 搜尋不到代理";
        public const string c_20000010 = "20000010 搜寻不到代理";
        public const string e_20000010 = "20000010 Agent not found";
        public const string j_20000010 = "20000010 エージェントが見つかりません";
        public const string k_20000010 = "20000010 에이전트를 검색할 수 없습니다";
        public const string h_20000010 = "20000010 ค้นหาตัวแทนไม่พบ";

        public const string t_20000014 = "20000014 兩次輸入的新密碼必須相同, 請重新輸入";
        public const string c_20000014 = "20000014 两次输入的新密码必须相同, 请重新输入";
        public const string e_20000014 = "20000014 Both of the new password entries must be identical; please enter again";
        public const string j_20000014 = "20000014 2回入力する新パスワードは同じである必要があります。再度入力してください。";
        public const string k_20000014 = "20000014  두개의 새 암호는 반드시 동일해야 합니다. 다시 입력하세요.";
        public const string h_20000014 = "20000014 รหัสผ่านใหม่สองครั้งต้องพิมพ์เหมือนกัน โปรดพิมพ์ใหม่";

        public const string t_20000015 = "20000015 新密碼與舊密碼不能相同, 請重新輸入";
        public const string c_20000015 = "20000015 新密码与旧密码不能相同, 请重新输入";
        public const string e_20000015 = "20000015 The new password cannot be the same as the old password; please enter again";
        public const string j_20000015 = "20000015 新パスワードと旧パスワードを同じにすることはできません。再度入力してください。";
        public const string k_20000015 = "20000015 새 암호가 이전 암호와 동일해서는 안 됩니다. 다시 입력하세요";
        public const string h_20000015 = "20000015 รหัสผ่านใหม่กับรหัสผ่านเก่าต้องพิมพ์ไม่เหมือนกัน โปรดพิมพ์ใหม่";

        public const string t_20000016 = "20000016 新密碼必須由數字組成";
        public const string c_20000016 = "20000016 新密码必须由数字组成";
        public const string e_20000016 = "20000016 The new password must consist of numbers";
        public const string j_20000016 = "20000016 新パスワードは数字で構成してください。";
        public const string k_20000016 = "20000016 새 암호는 반드시 숫자로 이루어져야 합니다";
        public const string h_20000016 = "20000016 รหัสผ่านใหม่ต้องประกอบด้วยตัวเลข";

        public const string t_10016005 = "10016005 密碼已經認證成功";
        public const string c_10016005 = "10016005 密码已经认证成功";
        public const string e_10016005 = "10016005 Password verified successfully";
        public const string j_10016005 = "10016005 パスワード認証成功";
        public const string k_10016005 = "10016005 암호 인증에 성공했습니다";
        public const string h_10016005 = "10016005 รหัสผ่านรับรองสำเร็จแล้ว";

        public const string t_10016006 = "10016006 請求逾時";
        public const string c_10016006 = "10016006 请求逾时";
        public const string e_10016006 = "10016006 Request timed out";
        public const string j_10016006 = "10016006 リクエストタイムアウト";
        public const string k_10016006 = "10016006 요청 시간 초과";
        public const string h_10016006 = "10016006 คำร้องหมดเวลา";

        public const string t_10016007 = "10016007 一次性動態密碼失敗並超出重試限制 (5次), 請於10分鍾後重試.";
        public const string c_10016007 = "10016007 一次性动态密码失败并超出重试限制 (5次), 请于10分钟后重试.";
        public const string e_10016007 = "10016007 One-time password failed and exceeded the maximum number of retries (5 times); please try again after 10 minutes.";
        public const string j_10016007 = "10016007 ワンタイムパスワードに失敗し、試行制限（5回）に達しました。10分後に再試行してください。";
        public const string k_10016007 = "10016007 일회성 동태 암호 실패 및 재시도 제한 초과 (5회), 10분 후에 다시 시도하세요";
        public const string h_10016007 = "10016007 รหัสผ่านแบบไดนามิกใช้ครั้งเดียวไม่สำเร็จและพิมพ์เกินจำนวนครั้ง (5 ครั้ง) โปรดรอ 10 นาทีแล้วค่อยลองใหม่";

        public const string t_10016010 = "10016010 一次性密碼失敗";
        public const string c_10016010 = "10016010 一次性密码失败";
        public const string e_10016010 = "10016010 One-time password failed";
        public const string j_10016010 = "10016010 ワンタイムパスワード失敗";
        public const string k_10016010 = "10016010 일회성 암호 실패";
        public const string h_10016010 = "10016010 รหัสผ่านใช้ครั้งเดียวไม่สำเร็จ";

        public const string t_10016011 = "10016011 交易認證密碼失敗";
        public const string c_10016011 = "10016011 交易认证密码失败";
        public const string e_10016011 = "10016011 Transaction password failed";
        public const string j_10016011 = "10016011 取引認証パスワード失敗";
        public const string k_10016011 = "10016011 거래 인증 암호 실패";
        public const string h_10016011 = "10016011 การรับรองรหัสผ่านการทำธุรกรรมไม่สำเร็จ";

        public const string t_10016012 = "10016012 賬戶已被鎖定, 請於10分鍾後重試";
        public const string c_10016012 = "10016012 帐户已被锁定, 请于10分钟后重试";
        public const string e_10016012 = "10016012 The account has been temporarily locked; please try again after 10 minutes";
        public const string j_10016012 = "10016012 アカウントがロックされています。10分後に再試行してください。";
        public const string k_10016012 = "10016012 계정이 정지되었습니다. 10분 후에 다시 시도하세요.";
        public const string h_10016012 = "10016012 บัญชีถูกล็อค โปรดรอ 10 นาทีแล้วค่อยลองใหม่";

        public const string t_10016013 = "10016013 交易認證密碼失敗并超出重試限制 (3次), 請重新交易.";
        public const string c_10016013 = "10016013 交易认证密码失败并超出重试限制 (3次), 请重新交易.";
        public const string e_10016013 = "10016013 Transaction password failed and exceeded the maximum number of retries (3 times); please re-submit your transaction.";
        public const string j_10016013 = "10016013 取引認証パスワードに失敗し、試行制限（3回）に達しました。再度取引してください。";
        public const string k_10016013 = "10016013 거래 인증 암호 실패 및 재시도 제한 초과 (3회), 다시 거래하세요.";
        public const string h_10016013 = "10016013 รับรองรหัสผ่านการทำธุรกรรมไม่สำเร็จ และพิมพ์เกินจำนวนครั้ง (3 ครั้ง) โปรดทำธุรกรรมใหม่";

        public const string t_10017002 = "10017002 搜尋不到代理";
        public const string c_10017002 = "10017002 搜寻不到代理";
        public const string e_10017002 = "10017002 Agent not found";
        public const string j_10017002 = "10017002 エージェントが見つかりません";
        public const string k_10017002 = "10017002 에이전트를 검색할 수 없습니다.";
        public const string h_10017002 = "10017002 ค้นหาตัวแทนไม่พบ";

        public const string t_10017006 = "10017006 賬戶已被鎖定, 請於10分鍾後重試";
        public const string c_10017006 = "10017006 帐户已被锁定, 请于10分钟后重试";
        public const string e_10017006 = "10017006 The account has been temporarily locked; please try again after 10 minutes";
        public const string j_10017006 = "10017006 アカウントがロックされています。10分後に再試行してください。";
        public const string k_10017006 = "10017006 계정이 정지되었습니다. 10분 후에 다시 시도하세요.";
        public const string h_10017006 = "10017006 บัญชีถูกล็อค โปรดรอ 10 นาทีแล้วค่อยลองใหม่";

        public const string t_10018001 = "10018001 賬戶已被鎖定, 請於10分鍾後重試";
        public const string c_10018001 = "10018001 帐户已被锁定, 请于10分钟后重试";
        public const string e_10018001 = "10018001 The account has been temporarily locked; please try again after 10 minutes";
        public const string j_10018001 = "10018001 アカウントがロックされています。10分後に再試行してください。";
        public const string k_10018001 = "10018001 계정이 정지되었습니다. 10분 후에 다시 시도하세요";
        public const string h_10018001 = "10018001 บัญชีถูกล็อค โปรดรอ 10 นาทีแล้วค่อยลองใหม่";

        public const string t_10018005 = "10018005 驗證超時";
        public const string c_10018005 = "10018005 验证超时";
        public const string e_10018005 = "10018005 Verification timed out";
        public const string j_10018005 = "10018005 認証タイムアウト";
        public const string k_10018005 = "10018005 인증 시간 초과";
        public const string h_10018005 = "10018005 หมดเวลารับรอง";

        public const string t_10018006 = "10018006 一次性密碼失敗並超出重試限制";
        public const string c_10018006 = "10018006 一次性密码失败并超出重试限制";
        public const string e_10018006 = "10018006 One-time password failed and exceeded the maximum number of retries";
        public const string j_10018006 = "10018006 ワンタイムパスワードに失敗し、試行制限に達しました";
        public const string k_10018006 = "10018006 일회성 암호 실패 및 재시도 제한 초과";
        public const string h_10018006 = "10018006 รหัสผ่านใช้ครั้งเดียวไม่สำเร็จและพิมพ์เกินจำนวนครั้ง ";

        public const string t_20001003 = "20001003 新密碼必須由6-10位數字組成";
        public const string c_20001003 = "20001003 新密码必须由6-10位数字组成";
        public const string e_20001003 = "20001003 The new password must consist of 6-10 numbers";
        public const string j_20001003 = "20001003 新パスワードは6-10ケタの数字で構成してください";
        public const string k_20001003 = "20001003 새 암호는 반드시 6-10개 숫자로 이루어져야 합니다.";
        public const string h_20001003 = "20001003 รหัสผ่านใหม่ต้องประกอบด้วยตัวเลข 6-10 หลัก";

        public const string t_10001008 = "10001008 戶口已停用,不能交收";
        public const string c_10001008 = "10001008 户口已停用,不能交收";
        public const string e_10001008 = "10001008 This account is no longer available for transaction";
        public const string j_10001008 = "10001008 アカウントは使用が停止されています。取引できません。";
        public const string k_10001008 = "10001008 정지된 계정이므로 거래할 수 없습니다.";
        public const string h_10001008 = "10001008 บัญชีได้งดใช้แล้ว ไม่สามารถรับส่งเงินได้";

        public const string t_10001009 = "10001009 無法轉賬, 請聯絡賬房88911100";
        public const string c_10001009 = "10001009 无法转账, 请联络账房88911100";
        public const string e_10001009 = "10001009 Unable to transfer; please contact the Cage: 88911100";
        public const string j_10001009 = "10001009 振替できません。会計（88911100）に連絡してください。";
        public const string k_10001009 = "10001009 계좌이체를 할 수 없습니다. 케이지88911100로 연락하세요.";
        public const string h_10001009 = "10001009 โอนเงินไม่ได้ โปรดติดต่อฝ่ายบัญชีที่เบอร์ 88911100";
    }
}