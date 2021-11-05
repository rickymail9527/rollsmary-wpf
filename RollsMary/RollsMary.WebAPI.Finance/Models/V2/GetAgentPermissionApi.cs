using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class Supreme_AgentInfo {

        [JsonProperty(PropertyName = "AgentCodeIn")]
        public string AgentCodeIn { get; set; }



    }
    public class Supreme_AgentPermissionListRt : BaseReq {
        [JsonProperty(PropertyName = "agentJson")]
        public List<Supreme_AgentInfo> AgentJson { get; set; }
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

    }

    public class Supreme_GetAgentsPermissionListResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<Supreme_AgentPermissionModel> Result { get; set; }
    }
    public class Supreme_AgentPermissionModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "functionCode")]
        public string FunctionCode { get; set; }

    }
    public class Supreme_GetAgentSelfPermissionResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<Supreme_AgentSelfPermissionModel> Result { get; set; }
    }
    public class Supreme_AgentSelfPermissionModel {
        [JsonProperty(PropertyName = "functionCode")]
        public string FunctionCode { get; set; }

    }

}