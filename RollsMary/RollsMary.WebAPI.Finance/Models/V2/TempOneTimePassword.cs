using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class TempOneTimePasswordRt {
        [JsonProperty(PropertyName = "licenseKey")]
        public string pLicenseKey { get; set; }

        [JsonProperty(PropertyName = "sysSource")]
        public string pSysSource { get; set; }

        [JsonProperty(PropertyName = "requestId")]
        public long pRequestId { get; set; }

        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }
    }

    public class TempOneTimePasswordRp {
    }
}