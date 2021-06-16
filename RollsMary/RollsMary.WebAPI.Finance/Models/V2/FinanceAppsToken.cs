namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class FinanceAppsToken {
        public string AppsId { get; set; }
        public string AgentCodeIn { get; set; }
        public string DialCode { get; set; }
        public string Tel { get; set; }
        public string OldTokenUID { get; set; }
        public string TokenUID { get; set; }
        public string HashKey { get; set; }
        public string DeviceType { get; set; }
        public string DeviceName { get; set; }
        public string IsPrivateMode { get; set; }
        public System.DateTime ExpireDateTime { get; set; }
    }
}