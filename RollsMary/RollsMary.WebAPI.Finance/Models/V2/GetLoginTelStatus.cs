using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetLoginTelStatusRt : BaseRt {
        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "captchaID")]
        public string pCaptchaID { get; set; }

        [JsonProperty(PropertyName = "captchaText")]
        public string pCaptchaText { get; set; }
    }

    public class GetLoginTelStatusRp {
        [JsonProperty(PropertyName = "appsStatus")]
        public string AppsStatus { get; set; }

        [JsonProperty(PropertyName = "isfirstLogin")]
        public string IsFirstLogin { get; set; }

        [JsonProperty(PropertyName = "needSpecialOTP")]
        public string NeedSpecialOTP { get; set; }

        [JsonProperty(PropertyName = "inactiveLogout")]
        public string InactiveLogout { get; set; }

        [JsonProperty(PropertyName = "needAuth")]
        public string NeedAuth { get; set; }

        [JsonProperty(PropertyName = "isResetPW")]
        public string IsResetPW { get; set; }

        [JsonProperty(PropertyName = "isTempPW")]
        public string IsTempPW { get; set; }

        [JsonProperty(PropertyName = "isAppForgetPw")]
        public string IsAppForgetPw { get; set; }

        [JsonProperty(PropertyName = "isFirstLoginResetPw")]
        public string IsFirstLoginResetPw { get; set; }

        [JsonProperty(PropertyName = "targetAgentCodeIn")]
        public string TargetAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "requestId")]
        public long? RequestId { get; set; }
    }
}