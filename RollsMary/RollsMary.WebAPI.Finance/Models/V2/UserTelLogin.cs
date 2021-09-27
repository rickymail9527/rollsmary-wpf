using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class UserTelLoginRt {
        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "appsPassword")]
        public string pAppsPassword { get; set; }

        [JsonProperty(PropertyName = "hashKey")]
        public string pHashKey { get; set; }

        [JsonProperty(PropertyName = "deviceName")]
        public string pDeviceName { get; set; }

        [JsonProperty(PropertyName = "deviceType")]
        public string pDeviceType { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }
    }

    public class UserTelLoginRp {
        [JsonProperty(PropertyName = "token")]
        public string token { get; set; }

        [JsonProperty(PropertyName = "isPrivate")]
        public bool isPrivate { get; set; }

        [JsonProperty(PropertyName = "agentPermission")]
        public GetAgentPermission agentPermission { get; set; }

        [JsonProperty(PropertyName = "rocketChat")]
        public LoginChatRoomRp rocketChat { get; set; }
    }
    public class Supreme_UserTelLoginRp {
        [JsonProperty(PropertyName = "token")]
        public string token { get; set; }

        [JsonProperty(PropertyName = "isPrivate")]
        public bool isPrivate { get; set; }

        [JsonProperty(PropertyName = "agentPermission")]
        public List<string> agentPermission { get; set; }

        [JsonProperty(PropertyName = "rocketChat")]
        public LoginChatRoomRp rocketChat { get; set; }
    }
}