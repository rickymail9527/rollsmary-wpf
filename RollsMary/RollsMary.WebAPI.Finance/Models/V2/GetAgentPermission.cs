using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentPermissionRt {
        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }
    }

    public class GetAgentPermissionRp {
        [JsonProperty(PropertyName = "agentPermission")]
        public GetAgentPermission agentPermission { get; set; }
    }
    public class Supreme_GetAgentPermissionRp {
        [JsonProperty(PropertyName = "agentPermission")]
        public List<string> agentPermission { get; set; }
    }
}