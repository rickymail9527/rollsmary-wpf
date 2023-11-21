using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerInsTranEditRt {
        [JsonProperty(PropertyName = "event_id")]
        public string PokaiAppRID { get; set; }

        //[JsonProperty(PropertyName = "poker_ins_tran_rid")]
        //public long PokerInsTranRID { get; set; }
    }
}
