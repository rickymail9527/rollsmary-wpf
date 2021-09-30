using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAppIVRRt {
        [JsonProperty(PropertyName = "licenseKey")]
        public string pLicenseKey { get; set; }

        [JsonProperty(PropertyName = "sysSource")]
        public string pSysSource { get; set; }

        [JsonProperty(PropertyName = "sysFunction")]
        public string pSysFunction { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }
    }

    public class GetAppIVRRp {
        [JsonProperty(PropertyName = "requestId")]
        public long RequestId { get; set; }
    }
}