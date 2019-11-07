using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    public class GetEAgentMDInfoRp {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("loyaltyRating")]
        public string LoyaltyRating { get; set; }
    }
}