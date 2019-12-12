using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class ResetPasswordRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "message")]
        public string Message { get; set; }

        [JsonProperty(PropertyName = "status_code")]
        public int StatusCode { get; set; }
    }
}