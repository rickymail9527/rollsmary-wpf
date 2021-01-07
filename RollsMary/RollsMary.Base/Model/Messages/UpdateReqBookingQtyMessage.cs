using Newtonsoft.Json;

namespace RollsMary.Base.Model {
    public class UpdateReqBookingQtyMessage {
        [JsonProperty("Usr")]
        public long wUserRid { get; set; }

        [JsonProperty("Qty")]
        public int wProgressQty { get; set; }
    }
}
