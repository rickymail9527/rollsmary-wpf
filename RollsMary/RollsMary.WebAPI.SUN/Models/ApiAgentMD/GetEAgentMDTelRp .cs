using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    public class GetEAgentMDTelRp {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("refRID")]
        public long RefRID { get; set; }
        [JsonProperty("recType")]
        public string RecType { get; set; }
        [JsonProperty("countryCode")]
        public string CountryCode { get; set; }
        [JsonProperty("tel")]
        public string Tel { get; set; }
        [JsonProperty("seq")]
        public int Seq { get; set; }
        [JsonProperty("relation")]
        public string Relation { get; set; }
        [JsonProperty("crtBy")]
        public long CrtBy { get; set; }
        [JsonProperty("crtByName")]
        public string CrtByName { get; set; }
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
        [JsonProperty("updByName")]
        public string UpdByName { get; set; }
    }
}