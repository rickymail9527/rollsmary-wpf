using System.Collections.Generic;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class GetForgotPasswordRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "id")]
        public long? ID { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string Status { get; set; }

        [JsonProperty(PropertyName = "users")]
        public List<GetForgotPasswordUserRp> Users { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string Message { get; set; }

        [JsonProperty(PropertyName = "status_code")]
        public int StatusCode { get; set; }
    }

    public class GetForgotPasswordUserRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "id")]
        public long? ID { get; set; }

        [JsonProperty(PropertyName = "agent_type")]
        public string AgentType { get; set; }

        [JsonProperty(PropertyName = "agent_code")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "old_agent_code")]
        public string OldAgentCode { get; set; }

        [JsonProperty(PropertyName = "agent_cn_name")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "agent_en_name")]
        public string AgentEName { get; set; }

        [JsonProperty(PropertyName = "account_type_name")]
        public string AccountTypeName { get; set; }

        [JsonProperty(PropertyName = "agent_tiers")]
        public string AgentTiers { get; set; }

        [JsonProperty(PropertyName = "active")]
        public bool Active { get; set; }

        [JsonProperty(PropertyName = "is_reset_password")]
        public bool IsResetPassword { get; set; }

        [JsonProperty(PropertyName = "dynamic_password")]
        public bool DynamicPassword { get; set; }

        [JsonProperty(PropertyName = "agentId")]
        public long? AgentId { get; set; }

        [JsonProperty(PropertyName = "authId")]
        public long? AuthId { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string AuthAgentCodeIn { get; set; }
    }
}