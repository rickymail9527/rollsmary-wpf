using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class SetPokerRollingCardRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "rollTranNo")]
        public string RollTranNo { get; set; }
    }
}