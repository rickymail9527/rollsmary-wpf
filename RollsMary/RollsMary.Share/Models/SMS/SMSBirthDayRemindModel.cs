using System;

namespace RollsMary.Share.Models.SMS {
    /// <summary>
    /// OP#16177 生日訊息
    /// </summary>
    public class SMSBirthDayRemindModel {


        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        private string __wAgentNickName;
        public string wAgentNickName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentNickName);
            }
            set {
                __wAgentNickName = value;
            }
        }
        public DateTime wBirthDate { get; set; }
        public string wGroupNo { get; set; }
        public string wAgentCode_Old { get; set; }
        public string wGiftName { get; set; }
        public string wContactTel { get; set; }
        public DateTime SendDateTime { get; set; }
    }
}
