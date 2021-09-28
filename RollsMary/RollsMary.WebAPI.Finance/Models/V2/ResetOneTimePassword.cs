using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class ResetOneTimePasswordRt : BaseRt {
        [JsonProperty(PropertyName = "licenseKey")]
        public string pLicenseKey { get; set; }

        [JsonProperty(PropertyName = "sysSource")]
        public string pSysSource { get; set; }

        [JsonProperty(PropertyName = "requestId")]
        public long pRequestId { get; set; }

    }

    public class ResetOneTimePasswordRp {
    }
}