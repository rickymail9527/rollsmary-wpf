using Newtonsoft.Json;

namespace RollsMary.WebAPI.RoliPad.Models.RequestModels {
    public class GetAgentByCodeRt {

        [JsonProperty(PropertyName = "wAgentCodeStr")]
        public string wAgentCodeStr { get; set; }

        [JsonProperty(PropertyName = "wIsOnlyAgent")]
        public bool wIsOnlyAgent { get; set; }

        [JsonProperty(PropertyName = "wLoginName")]
        public string wLoginName { get; set; }
    }


}