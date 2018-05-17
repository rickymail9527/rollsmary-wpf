using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SMS {
    /// <summary>
    /// OP#16177 生日訊息
    /// </summary>
    public class SMSBirthDayRemindModel {
        public string wAgentCName { get; set; }
        public string wAgentNickName { get; set; }
        public DateTime wBirthDate { get; set; }
        public string wGroupNo { get; set; }
        public string wAgentCode_Old { get; set; }
        public string wGiftName { get; set; }
        public string wContactTel { get; set; }
        public DateTime SendDateTime { get; set; }
    }
}
