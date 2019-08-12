using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class GetEAgentMDInfoRp
    {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("refRID")]
        public long wRefRID { get; set; }
        [JsonProperty("loyaltyRating")]
        public string wLoyaltyRating { get; set; }
        [JsonProperty("fundSourceRemark")]
        public string wFundSourceRemark { get; set; }
    }
}