using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerLoginAccountRt : ResponseBaseModel {
        [JsonProperty(PropertyName = "password")]
        public string Password { get; set; }
    }
}
