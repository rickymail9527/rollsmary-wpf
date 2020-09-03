namespace RollsMary.Share.Models.SMS {

    public class SMSAgentWelcomeModel {
        public string wAgentCode { get; set; }
        public string wAgentCName {
            get {
                return wCName;
            }
        }


        private string __wCName;
        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }
        public string wSex { get; set; }
        public string wAgentCode_Old { get; set; }
    }
}