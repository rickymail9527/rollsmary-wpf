using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class Supreme_SetProcessAgentAuthWithPermission_Rt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }


        [JsonProperty(PropertyName = "agentPermission")]
        public List<string> AgentPermission { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "authDialCode")]
        public string AuthDialCode { get; set; }

        [JsonProperty(PropertyName = "authTel")]
        public string AuthTel { get; set; }

        [JsonProperty(PropertyName = "authName")]
        public string AuthName { get; set; }
        /// <summary>
        /// the process type of agent auth
        /// <list type="bullet">
        /// <item>I : Insert;</item>
        /// <item>U : Update;</item>
        /// <item>D : Disable;</item>
        /// </list>
        /// </summary>
        [JsonProperty(PropertyName = "authProcessType")]
        public string AuthProcessType { get; set; }
        [JsonProperty(PropertyName = "updBy")]
        public int UpdBy { get; set; }
    }
    public class Supreme_SetProcessAgentAuthWithPermission_APIRt : BaseReq {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }


        [JsonProperty(PropertyName = "agentPermission")]
        public List<string> AgentPermission { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "authDialCode")]
        public string AuthDialCode { get; set; }

        [JsonProperty(PropertyName = "authTel")]
        public string AuthTel { get; set; }

        [JsonProperty(PropertyName = "authName")]
        public string AuthName { get; set; }
        /// <summary>
        /// the process type of agent auth
        /// <list type="bullet">
        /// <item>I : Insert;</item>
        /// <item>U : Update;</item>
        /// <item>D : Disable;</item>
        /// </list>
        /// </summary>
        [JsonProperty(PropertyName = "authProcessType")]
        public string AuthProcessType { get; set; }
        [JsonProperty(PropertyName = "updBy")]
        public int UpdBy { get; set; }
    }

    public class Supreme_SetProcessAgentAuthWithPermissionResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<Supreme_SetProcessAgentAuthWithPermissionAPI> Result { get; set; }
    }
    public class Supreme_SetProcessAgentAuthWithPermissionRp {
        private List<Supreme_SetProcessAgentAuthWithPermissionAPI> _Lst = new List<Supreme_SetProcessAgentAuthWithPermissionAPI>();
        [JsonProperty(PropertyName = "dataList")]
        public List<Supreme_SetProcessAgentAuthWithPermissionAPI> Lst { get { return _Lst; } set { _Lst = value; } }
    }
    public class Supreme_SetProcessAgentAuthWithPermissionAPI {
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