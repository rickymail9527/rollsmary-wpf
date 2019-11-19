using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {

    public class SetNewLoginPasswordRt {
        [JsonProperty(PropertyName = "agentId")]
        public long? AgentId { get; set; }

        [JsonProperty(PropertyName = "oldPassword")]
        public string OldPassword { get; set; }

        [JsonProperty(PropertyName = "newPassword")]
        public string NewPassword { get; set; }
    }
}
