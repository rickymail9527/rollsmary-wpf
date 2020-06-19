using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    public class GetCreditControlContactPastResponseItemRp {
        [JsonProperty("rowNum")]
        public System.Nullable<long> RowNum { get; set; }
        [JsonProperty("responseDate")]
        public System.Nullable<System.DateTime> ResponseDate { get; set; }
        [JsonProperty("response")]
        public string Response { get; set; }
    }
}