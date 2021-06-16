using RollsMary.Share.Helper;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.SC.Models.ResponseModel {
    public class SC_CheckAgentPointRp : WsMsg {
        public int wCode { get; set; }
        [JsonProperty(PropertyName = "message")]
        public string wMessage { get; set; }

        [JsonProperty(PropertyName = "tx_i_remain_amount")]
        public decimal wOutstandingPoints { get; set; }
        [JsonProperty(PropertyName = "tx_o_remain_amount")]
        public decimal wOutstandingShoping { get; set; }
    }
}