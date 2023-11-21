using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V4 {
    public class GetAgentDetailsRt {
        [JsonProperty(PropertyName = "agentLoginId")]
        public string pAgentCode_Old { get; set; }
    }
}