using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1
{
    public class AgentChatLoginRt
    {
        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }
    }

    public class AgentChatLoginRp
    {
        [JsonProperty(PropertyName = "rocketChat")]
        public LoginChatRoomRp rocketChat { get; set; }
    }
    
}