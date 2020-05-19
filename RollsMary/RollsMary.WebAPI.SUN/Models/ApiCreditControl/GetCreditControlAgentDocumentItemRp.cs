using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    public class GetCreditControlAgentDocumentItemRp {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("docName")]
        public string DocName { get; set; }
        [JsonProperty("docExt")]
        public string DocExt { get; set; }
        [JsonProperty("type")]
        public string Type { get; set; }
        [JsonProperty("des")]
        public string Des { get; set; }
        [JsonProperty("status")]
        public string Status { get; set; }
        [JsonProperty("updBy")]
        public System.Nullable<long> UpdBy { get; set; }
        [JsonProperty("updDt")]
        public System.Nullable<System.DateTime> UpdDt { get; set; }
        [JsonProperty("updByCName")]
        public string UpdByCName { get; set; }
        [JsonProperty("sizeType")]
        public System.Nullable<char> SizeType { get; set; }
    }
}