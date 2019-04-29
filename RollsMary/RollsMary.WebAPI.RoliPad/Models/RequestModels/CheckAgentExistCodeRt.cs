using Newtonsoft.Json;

namespace RollsMary.WebAPI.RoliPad.Models.RequestModels {
    public class CheckAgentExistCodeRt {

        [JsonProperty(PropertyName = "wUpperAgentCodeIn")]
        public string wUpperAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "wGroupNo")]
        public string wGroupNo { get; set; }

        [JsonProperty(PropertyName = "wAgentNum")]
        public string wAgentNum { get; set; }

        [JsonProperty(PropertyName = "wAgentCode_Old")]
        public string wAgentCode { get; set; }
    }


}