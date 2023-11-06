using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class AgentTelLoginRt {
        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "appsPassword")]
        public string pAppsPassword { get; set; }
        
        [JsonProperty(PropertyName = "isPrivate")]
        public bool pIsPrivate { get; set; }

        [JsonProperty(PropertyName = "deviceName")]
        public string pDeviceName { get; set; }

        [JsonProperty(PropertyName = "deviceType")]
        public string pDeviceType { get; set; }

        [JsonProperty(PropertyName = "hashKey")]
        public string pHashKey { get; set; }

        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }
    }

    public class AgentTelLoginRp {
        [JsonProperty(PropertyName = "token")]
        public string token { get; set; }

        [JsonProperty(PropertyName = "isPrivate")]
        public bool isPrivate { get; set; }

        [JsonProperty(PropertyName = "agentPermission")]
        public GetAgentPermission agentPermission { get; set; }

        [JsonProperty(PropertyName = "loginType")]
        public string loginType { get; set; }

        [JsonProperty(PropertyName = "rocketChat")]
        public LoginChatRoomRp rocketChat { get; set; }
    }
}