using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class SetAgentSelfPermissionRt {
        [JsonProperty(PropertyName = "agentLogin")]
        //public string AgentCode { get; set; }
        public string agentLogin { get; set; }

        [JsonProperty(PropertyName = "agentExternalId")]
        //public string AgentCodeIn { get; set; }
        public string agentExternalId { get; set; }

        [JsonProperty(PropertyName = "agentName")]
        //public string AgentCName { get; set; }
        public string agentName { get; set; }

        [JsonProperty(PropertyName = "agentTypeCd")]
        //public string AgentTypeCd { get; set; }
        public string agentTypeCd { get; set; }

        [JsonProperty(PropertyName = "agentAuthIdentity")]
        //public string AgentAuthIdentity { get; set; }
        public string agentAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "permissions")]
        //public string Permissions { get; set; }
        public List<string> permissions { get; set; }
    }


    public class SetAgentPermission {
        [JsonProperty(PropertyName = "code")]
        public int code { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string message { get; set; }
    }
}