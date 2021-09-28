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

    // added on 27/09/2021
    // new models for DotNetCore apis (V5 onwards)

    public class Supreme_CheckAgentPermissionRt : BaseReq {
        [JsonProperty(PropertyName = "agentCodeInJson")]
        public string AgentCodeInJson { get; set; }
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
        [JsonProperty(PropertyName = "permission")]
        public string Permission { get; set; }
    }


    public class Supreme_CheckAgentPermissionResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<Supreme_CheckAgentPermissionModel> Result { get; set; }
    }

    public class Supreme_CheckAgentPermissionModel {
        [JsonProperty(PropertyName = "agentExternalIds")]
        public List<string> agentExternalIds { get; set; }


 

    }
    

}