using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class CheckAgentPermissionRt {
        [JsonProperty(PropertyName = "agentExternalId")]
        public string agentExternalId { get; set; }

        [JsonProperty(PropertyName = "permission")]
        public string permission { get; set; }

    }

}