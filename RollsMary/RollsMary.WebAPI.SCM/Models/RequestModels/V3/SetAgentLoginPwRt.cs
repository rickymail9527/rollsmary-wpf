using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class SetAgentLoginPwRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "oldPassword")]
        public string pOldWebPassword { get; set; }

        [JsonProperty(PropertyName = "newPassword")]
        public string pNewWebPassword { get; set; }
    }
}