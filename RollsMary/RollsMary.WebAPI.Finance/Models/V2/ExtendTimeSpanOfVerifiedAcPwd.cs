using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class ExtendTimeSpanOfVerifiedAcPwdRt : BaseRt {

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

    }

    public class ExtendTimeSpanOfVerifiedAcPwdRp {
        [JsonProperty(PropertyName = "keyDeadline")]
        public System.DateTime? pKeyDeadline { get; set; }
    }
}