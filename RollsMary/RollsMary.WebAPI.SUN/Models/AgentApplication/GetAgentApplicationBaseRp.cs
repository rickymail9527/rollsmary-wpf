using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    public abstract class GetAgentApplicationBaseRp {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("refNo")]
        public string RefNo { get; set; }
        [JsonProperty("applicationGrp")]
        public string ApplicationGrp { get; set; }
        [JsonProperty("createdBy")]
        public long CreatedBy { get; set; }
        [JsonProperty("createdByName")]
        public string CreatedByName { get; set; }

        private AgentApplicationStatus _recStatus;
        [JsonProperty("recStatus")]
        [JsonConverter(typeof(StringEnumConverter))]
        public AgentApplicationStatus RecStatusName {
            get {
                if (_recStatus == AgentApplicationStatus.UNKNOWN)
                    _recStatus = (AgentApplicationStatus)RecStatus;
                return _recStatus;
            }
        }
        [JsonIgnore]
        public char RecStatus { get; set; }

        [JsonProperty("mainType")]
        public string MainType { get; set; }
        [JsonProperty("curDateTime")]
        public DateTime CurDateTime { get; set; }
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("agentCode_Display")]
        public string AgentCode_Display { get; set; }
        [JsonProperty("agentCName")]
        public string AgentCName { get; set; }
        [JsonProperty("agentEName")]
        public string AgentEName { get; set; }
        [JsonProperty("agentNickName")]
        public string AgentNickName { get; set; }
        [JsonProperty("appliedBy")]
        public long? AppliedBy { get; set; }
        [JsonProperty("appliedByName")]
        public string AppliedByName { get; set; }
        [JsonProperty("appliedDt")]
        public DateTime? AppliedDt { get; set; }
    }
}