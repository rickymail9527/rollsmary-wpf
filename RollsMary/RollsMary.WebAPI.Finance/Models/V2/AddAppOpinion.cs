using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class AddAppOpinionRt : BaseRt {
        [JsonProperty(PropertyName = "title")]
        public string pTitle { get; set; }

        [JsonProperty(PropertyName = "content")]
        public string pContent { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string pAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string pAgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string pCName { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string pAccountType { get; set; }

        [JsonProperty(PropertyName = "authIdentity")]
        public string pAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "isSendEmail")]
        public bool? isSendEmail { get; set; }
    }
    public class AddAppOpinionRp {
    }

    public class AgentAddAppOpinionRt {
        [JsonProperty(PropertyName = "title")]
        public string title { get; set; }

        [JsonProperty(PropertyName = "content")]
        public string content { get; set; }

        [JsonProperty(PropertyName = "agentExternalId")]
        public string agentExternalId { get; set; }

        [JsonProperty(PropertyName = "agentGroupName")]
        public string agentGroupName { get; set; }

        [JsonProperty(PropertyName = "agentLogin")]
        public string agentLogin { get; set; }

        [JsonProperty(PropertyName = "agentName")]
        public string agentName { get; set; }

        [JsonProperty(PropertyName = "agentTypeCd")]
        public string agentTypeCd { get; set; }

        [JsonProperty(PropertyName = "agentAuthIdentity")]
        public string agentAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "countryDialingCd")]
        public string countryDialingCd { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string phoneNo { get; set; }

        [JsonProperty(PropertyName = "isSendEmail")]
        public bool? isSendEmail { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string appsId { get; set; }
    }

    public class AgentAddAppOpinionRp : BaseReponseModel {
    }
}