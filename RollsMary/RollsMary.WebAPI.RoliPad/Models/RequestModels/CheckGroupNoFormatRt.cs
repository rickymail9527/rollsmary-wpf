using Newtonsoft.Json;

namespace RollsMary.WebAPI.RoliPad.Models.RequestModels {
    public class CheckGroupNoFormatRt {

        [JsonProperty(PropertyName = "wGroupNo")]
        public string wGroupNo { get; set; }

        [JsonProperty(PropertyName = "wUpLvGroupNo")]
        public string wUpLvGroupNo { get; set; }

        [JsonProperty(PropertyName = "wAgentLevel")]
        public int wAgentLevel { get; set; }
    }


}