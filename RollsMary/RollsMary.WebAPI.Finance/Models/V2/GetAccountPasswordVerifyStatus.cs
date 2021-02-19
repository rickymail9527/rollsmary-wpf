using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAccountPasswordVerifyStatusRt : BaseRt {
        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }
    }

    public class GetAccountPasswordVerifyStatusRp {
        [JsonProperty(PropertyName = "keyExists")]
        public bool pExists { get; set; }

        [JsonProperty(PropertyName = "keyStatus")]
        public string pStatus { get; set; }

        [JsonProperty(PropertyName = "keyTimeToLive")]
        public System.TimeSpan? pKeyTimeToLive { get; set; }

        [JsonProperty(PropertyName = "keyDeadline")]
        public System.DateTime? pKeyDeadline { get; set; }

    }

}