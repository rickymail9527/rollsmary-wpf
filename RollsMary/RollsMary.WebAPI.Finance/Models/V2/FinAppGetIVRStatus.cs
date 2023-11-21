using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class FinAppGetIVRStatusRt : BaseRt {
        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "actionType")]
        public string pActionType { get; set; }
    }
    public class FinAppGetIVRStatusRp {
        [JsonProperty(PropertyName = "guid")]
        public string pRefGuid { get; set; }
    }
}