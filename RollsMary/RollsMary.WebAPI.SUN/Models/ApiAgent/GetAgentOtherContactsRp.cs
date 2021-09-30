using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent {
    public class GetAgentOtherContactsRp {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("fullName")]
        public string FullName { get; set; }
        [JsonProperty("dialCode")]
        public string DialCode { get; set; }
        [JsonProperty("tel")]
        public string Tel { get; set; }
        [JsonProperty("countryCode")]
        public string CountryCode { get; set; }
        [JsonProperty("relation")]
        public string Relation { get; set; }
    }
}