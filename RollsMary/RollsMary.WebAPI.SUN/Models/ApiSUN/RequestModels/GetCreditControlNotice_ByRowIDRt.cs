using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels {
    public class GetCreditControlNotice_ByRowIDRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }

    }
}