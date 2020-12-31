using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent.Domain {
    [Serializable]
    [JsonObject]
    public class SetAgentOtherContactsInput {
        public long RowID { get; set; }
        public string AgentCodeIn { get; set; }
        public string FullName { get; set; }
        public string DialCode { get; set; }
        public string Tel { get; set; }
        public string CountryCode { get; set; }
        public string Relation { get; set; }
        public char RecordStatus { get; set; }
    }
}