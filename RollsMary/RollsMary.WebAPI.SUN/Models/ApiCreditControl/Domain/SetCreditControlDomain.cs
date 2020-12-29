using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl.Domain {
    [Serializable]
    [JsonObject]
    public class SetCreditControlDomain {
        public string AgentCodeIn { get; set; }
        public string Remark { get; set; }
        public string Summary { get; set; }
        public char RecStatus { get; set; }
        public long CrtBy { get; set; }
        public long UpdBy { get; set; }
        public char RecordState { get; set; }
    }
}