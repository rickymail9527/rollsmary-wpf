using Newtonsoft.Json;

namespace RollsMary.Queue.Model.Api.RequestModels {
    public class ResetPasswordRt {
        [JsonProperty(PropertyName = "userType")]
        public string userType { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string agentCodeIn { get; set; }
    }
}
