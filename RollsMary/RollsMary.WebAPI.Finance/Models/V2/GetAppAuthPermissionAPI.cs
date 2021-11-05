using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class Supreme_GetAppAuthPermissionRt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "authDialCode")]
        public string AuthDialCode { get; set; }

        [JsonProperty(PropertyName = "authTel")]
        public string AuthTel { get; set; }


    }
    public class Supreme_GetAppAuthPermission_APIRt : BaseReq {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "authDialCode")]
        public string AuthDialCode { get; set; }

        [JsonProperty(PropertyName = "authTel")]
        public string AuthTel { get; set; }
    }

    public class Supreme_GetAppAuthPermissionResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetAppAuthPermissionAPI> Result { get; set; }
    }
    public class Supreme_GetAppAuthPermissionRp {
        private List<GetAppAuthPermissionAPI> _Lst = new List<GetAppAuthPermissionAPI>();
        [JsonProperty(PropertyName = "dataList")]
        public List<GetAppAuthPermissionAPI> Lst { get { return _Lst; } set { _Lst = value; } }
    }
    public class GetAppAuthPermissionAPI {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
        [JsonProperty(PropertyName = "functionCode")]
        public string FunctionCode { get; set; }
        [JsonProperty(PropertyName = "recType")]
        public string RecType { get; set; }
        [JsonProperty(PropertyName = "recStatus")]
        public string RecStatus { get; set; }
    }
}