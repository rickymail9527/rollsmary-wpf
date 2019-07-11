using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerTableSeatLstRt {
        [JsonProperty(PropertyName = "poker_tran_rid")]
        public long? PokerTranRID { get; set; }

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "table_rid")]
        public long? TableRID { get; set; }
    }
}