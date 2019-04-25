using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerInsTranDtlRt {
        [JsonProperty(PropertyName = "poker_ins_tran_rid")]
        public long PokerInsTranRID { get; set; }
    }
}
