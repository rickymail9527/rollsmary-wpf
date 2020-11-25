namespace RollsMary.Data.RequestModels.IVR {

    public class SetAPIOtpRt : Share.Models.BaseRt {
        public string pGuid { get; set; }
        public string pDialCode { get; set; }
        public string pTel { get; set; }
        public string pAgentCodeIn { get; set; }
        public string pLang { get; set; }
    }

    public class SetRequestIdModel {
        public string LicenseKey { get; set; }
        public string RecType { get; set; }
        public string ProcessType { get; set; }
        public string AppsId { get; set; }
        public string DialCode { get; set; }
        public string Tel { get; set; }
        public string AgentCodeIn { get; set; }
        public string AgentCodeIn_Auth { get; set; }
        public string ReferGuid { get; set; }
        public string QueryStr { get; set; }
        public string PasswordType { get; set; }
    }
}