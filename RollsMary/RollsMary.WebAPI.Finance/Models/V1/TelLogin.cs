using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class TelLoginRt {
        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "appsPassword")]
        public string pAppsPassword { get; set; }

        //[JsonProperty(PropertyName = "deviceName")]
        //public string pDeviceName { get; set; }

        //[JsonProperty(PropertyName = "deviceType")]
        //public string pDeviceType { get; set; }
    }

    public class TelLoginRp {

        [JsonProperty(PropertyName = "isPrivate")]
        public bool isPrivate { get; set; }

        private List<TelLoginModel> _Lst = new List<TelLoginModel>();
        [JsonProperty(PropertyName = "dataList")]
        public List<TelLoginModel> Lst { get { return _Lst; } set { _Lst = value; } }

    }

    public class TelLoginModel {
        [JsonProperty(PropertyName = "parentAgentCodeIn")]
        public string ParentAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "parentAgentLoginId")]
        public string ParentAgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "parentAgentCode")]
        public string ParentAgentCode { get; set; }

        [JsonProperty(PropertyName = "parentAgentCodeDisplay")]
        public string ParentAgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "parentAgentCName")]
        public string ParentAgentCName { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string AgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "accountType")]
        public string AccountType { get; set; }

        [JsonProperty(PropertyName = "accountTypeCName")]
        public string AccountTypeCName { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string Type { get; set; }

        [JsonProperty(PropertyName = "authIdentity")]
        public string AuthIdentity { get; set; }

        [JsonProperty(PropertyName = "appsStatus")]
        public string AppsStatus { get; set; }

        [JsonProperty(PropertyName = "isSamePassword")]
        public string IsSamePassword { get; set; }

        [JsonProperty(PropertyName = "isPrivatePwdSet")]
        public string IsPrivatePwdSet { get; set; }

        [JsonProperty(PropertyName = "isAgree")]
        public string IsAcceptAgreement { get; set; }

        [JsonProperty(PropertyName = "needSpecialOTP")]
        public string NeedSpecialOTP { get; set; }

    }

}