using Newtonsoft.Json;

namespace RollsMary.WebAPI.SC.Models.ResponseModel {
    public class SUNPOS_CheckAgentPointRp : SUNPOS_BaseRp {
        [JsonProperty(PropertyName = "tx_i_remain_amount")]
        public decimal wOutstandingPoints { get; set; }

        [JsonProperty(PropertyName = "tx_o_remain_amount")]
        public decimal wOutstandingShoping { get; set; }
    }
}