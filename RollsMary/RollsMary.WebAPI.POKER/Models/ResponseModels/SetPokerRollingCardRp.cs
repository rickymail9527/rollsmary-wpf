using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class SetPokerRollingCardRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "roll_tran_no")]
        public string RollTranNo { get; set; }
    }
}