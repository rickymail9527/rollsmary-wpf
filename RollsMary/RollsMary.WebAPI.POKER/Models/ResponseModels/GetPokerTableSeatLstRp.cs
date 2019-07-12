using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class GetPokerTableSeatLstRp {
        [JsonProperty(PropertyName = "poker_tran_id")]
        public long PokerTranRID { get; set; }

        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        [JsonProperty(PropertyName = "table_rid")]
        public long TableRID { get; set; }

        [JsonProperty(PropertyName = "seat_id")]
        public int SeatID { get; set; }

        [JsonProperty(PropertyName = "seat_type")]
        public string SeatType { get; set; }
    }
}