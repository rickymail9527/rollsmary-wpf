using Newtonsoft.Json;

namespace RollsMary.WebAPI.RoliPad.Models.RequestModels {
    public class GetAgentByCodeRt {

        [JsonProperty(PropertyName = "wAgentCodeStr")]
        public string wAgentCodeStr { get; set; }
    }


}