using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class AgentLoginRp {
        [JsonProperty(PropertyName = "id")]
        public long ID { get; set; }

        [JsonProperty(PropertyName = "agent_type")]
        public string AgentType { get; set; }

        [JsonProperty(PropertyName = "agent_code")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "agent_code_display")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "old_agent_code")]
        public string AgentCodeOld { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_cn_name")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "agent_en_name")]
        public string AgentEName { get; set; }

        [JsonProperty(PropertyName = "account_type_name")]
        public string AccountTypeName { get; set; }

        [JsonProperty(PropertyName = "agent_tiers")]
        public string AgentTiers { get; set; }


        [JsonProperty(PropertyName = "mobileId")]
        public int MobileId { get; set; }

        [JsonProperty(PropertyName = "agentId")]
        public long AgentId { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn2 { get; set; }

        [JsonProperty(PropertyName = "authId")]
        public long? AuthId { get; set; }

        [JsonProperty(PropertyName = "is_same")]
        public bool IsSame { get { return true; } }
    }
}
