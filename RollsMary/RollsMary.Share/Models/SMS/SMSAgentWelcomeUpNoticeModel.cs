using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSAgentWelcomeUpNoticeModel {
        public string wUpAgentCode_Display { get; set; }
        public string wUpAgentCName { get; set; }
        public string wUpAgentEName { get; set; }
        public string wAgentCode_Display { get; set; }
        public string wAgentCName { get; set; }
        public string wAgentEName { get; set; }
        public string wCompCName { get; set; }
        public string wCompEName { get; set; }
        public string wCreateAccUser { get; set; }
        public string wFollowByUser { get; set; }
        public char wSex { get; set; }
        public DateTime wCreateDate { get; set; }
    }
}