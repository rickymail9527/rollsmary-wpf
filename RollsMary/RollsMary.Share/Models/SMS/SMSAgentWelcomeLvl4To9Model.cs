using System;

namespace RollsMary.Share.Models.SMS {
    public class SMSAgentWelcomeLvl4To9Model {


        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }
        public string wAgentCode_Old { get; set; }


        private string __wUpLvlAgentCName;
        public string wUpLvlAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wUpLvlAgentCName);
            }
            set {
                __wUpLvlAgentCName = value;
            }
        }
        public string wUpLvlAgentCode_Old { get; set; }
        public string wUpLvlVIPAgentFollowStr { get; set; }
        public int wAgentLevel { get; set; }
        public DateTime wCreateDate { get; set; }
    }
}
