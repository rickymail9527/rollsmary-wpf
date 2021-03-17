using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetLoginAppSettingsRt : BaseRt {
        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }
    }

    public class GetLoginAppSettingsRp {

        [JsonProperty(PropertyName = "needSpecialOTP")]
        public string NeedSpecialOTP { get; set; }

        [JsonProperty(PropertyName = "inactiveLogout")]
        public string InactiveLogout { get; set; }

        [JsonProperty(PropertyName = "needAuth")]
        public string NeedAuth { get; set; }
    }
}