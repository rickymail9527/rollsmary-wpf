using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentAppAuthList_Rt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

    }
    public class Supreme_GetAppAuthSettingList_ByTe_APIRt : BaseReq {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

    }

    public class Supreme_GetAppAuthSettingList_ByTelResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetAgentAppAuthListAPI> Result { get; set; }
    }
    public class GetAgentAppAuthListRp {
        private List<GetAgentAppAuthListAPI> _Lst = new List<GetAgentAppAuthListAPI>();
        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentAppAuthListAPI> Lst { get { return _Lst; } set { _Lst = value; } }
    }
    public class GetAgentAppAuthListAPI {
        [JsonProperty(PropertyName = "appAuthAgentCodeIn")]
        public string AppAuthAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "appAuthDialCode")]
        public string AppAuthDialCode { get; set; }
        [JsonProperty(PropertyName = "appAuthTel")]
        public string AppAuthTel { get; set; }
        [JsonProperty(PropertyName = "authName")]
        public string AuthName { get; set; }

    }
}