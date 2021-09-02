using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class FinAppTelLoginRt {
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

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }
    }

    public class FinAppTelLoginRp {

        [JsonProperty(PropertyName = "isPrivate")]
        public bool isPrivate { get; set; }

        private List<FinAppTelLoginModel> _Lst = new List<FinAppTelLoginModel>();
        [JsonProperty(PropertyName = "dataList")]
        public List<FinAppTelLoginModel> Lst { get { return _Lst; } set { _Lst = value; } }

    }

    public class FinAppTelLoginModel {
        [JsonProperty(PropertyName = "appsStatus")]
        public string AppsStatus { get; set; }

        [JsonProperty(PropertyName = "isPrivatePwdSet")]
        public string IsPrivatePwdSet { get; set; }

        [JsonProperty(PropertyName = "isAgree")]
        public string IsAcceptAgreement { get; set; }

        [JsonProperty(PropertyName = "needSpecialOTP")]
        public string NeedSpecialOTP { get; set; }

        [JsonProperty(PropertyName = "needResignTC")]
        public string NeedResignTC { get; set; }

        [JsonProperty(PropertyName = "routingKeySuffix")]
        public string RoutingKeySuffix { get; set; }
    }
}