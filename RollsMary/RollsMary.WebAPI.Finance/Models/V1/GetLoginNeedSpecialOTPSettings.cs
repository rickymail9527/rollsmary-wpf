using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetLoginNeedSpecialOTPSettingsRt {
        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }
    }

    public class GetLoginNeedSpecialOTPSettingsRp {
    
        [JsonProperty(PropertyName = "needSpecialOTP")]
        public string NeedSpecialOTP { get; set; }

        [JsonProperty(PropertyName = "inactiveLogout")]
        public string InactiveLogout { get; set; }

        [JsonProperty(PropertyName = "needAuth")]
        public string NeedAuth { get; set; }
    }
}