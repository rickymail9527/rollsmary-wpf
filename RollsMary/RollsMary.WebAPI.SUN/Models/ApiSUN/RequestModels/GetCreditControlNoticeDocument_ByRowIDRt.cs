using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels
{
    public class GetCreditControlNoticeDocument_ByRowIDRt
    {
        [JsonProperty("rowID")]
        public long RowID { get; set; }

    }
}