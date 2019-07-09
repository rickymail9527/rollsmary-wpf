using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class SetPokerRollingCardRp {
        [JsonProperty(PropertyName = "rollTranNo")]
        public string RollTranNo { get; set; }
    }
}