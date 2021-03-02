using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class SetSendTPWDRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "verificationCode")]
        public string VerificationCode { get; set; }

        [JsonProperty(PropertyName = "captcha_code")]
        public string CaptchaCode { get; set; }

        [JsonProperty(PropertyName = "captcha_token")]
        public string CaptchaToken { get; set; }

        [JsonProperty(PropertyName = "TPWD")]
        public int TPWD { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string Message { get; set; }

        [JsonProperty(PropertyName = "status_code")]
        public int StatusCode { get; set; }
    }
}