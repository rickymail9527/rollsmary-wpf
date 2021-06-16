using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class CheckAgentPermissionRt {
        [JsonProperty(PropertyName = "agentExternalIds")]
        public string agentExternalIds { get; set; }

        [JsonProperty(PropertyName = "permission")]
        public string permission { get; set; }

    }

    public class CheckAgentPermissionRp : BaseReponseModel {
        [JsonProperty(PropertyName = "agentExternalIds")]
        public List<string> agentExternalIds { get; set; }

    }

}