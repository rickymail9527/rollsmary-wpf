using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GenInsuranceRationRt {
        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }
    }
}
