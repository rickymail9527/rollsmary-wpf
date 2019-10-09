namespace RollsMary.Share.Models.SMS {

    public class SMSAgentWelcomeModel {
        public string wAgentCode { get; set; }
        public string wAgentCName { get { return wCName; } }
        public string wCName { get; set; }
        public string wSex { get; set; }
        public string wAgentCode_Old { get; set; }
    }
}