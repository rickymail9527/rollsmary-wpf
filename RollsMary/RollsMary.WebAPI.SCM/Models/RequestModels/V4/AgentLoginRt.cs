using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V4 {
    public class AgentLoginRt {
        [JsonProperty(PropertyName = "loginId")]
        public string LoginID { get; set; }

        [JsonProperty(PropertyName = "loginPw")]
        public string LoginPW { get; set; }

        [JsonProperty(PropertyName = "platform")]
        public string pPlatform { get; set; }
    }
}