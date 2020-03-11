using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {

    public class SetNewLoginPasswordRt {

        [JsonProperty(PropertyName = "mobileId")]
        public long? mobileId { get; set; }

        [JsonProperty(PropertyName = "areaCode")]
        public string AreaCode { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string PhoneNo { get; set; }

        [JsonProperty(PropertyName = "agentId")]
        public long? AgentId { get; set; }

        [JsonProperty(PropertyName = "authId")]
        public long? AuthId { get; set; }

        [JsonProperty(PropertyName = "oldPassword")]
        public string OldPassword { get; set; }

        [JsonProperty(PropertyName = "newPassword")]
        public string NewPassword { get; set; }

        [JsonProperty(PropertyName = "newPasswordConfirmation")]
        public string NewPasswordConfirmation { get; set; }

    }
}
