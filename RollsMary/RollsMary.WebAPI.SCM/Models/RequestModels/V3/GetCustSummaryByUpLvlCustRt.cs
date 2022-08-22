using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class GetCustSummaryByUpLvlCustRt {
        [JsonProperty(PropertyName = "upLevelCustomerRid")]
        public long pUpLvlCustomerRid { get; set; }

        [JsonProperty(PropertyName = "searchStr")]
        public string pSearchStr { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string pStatus { get; set; }

        [JsonProperty(PropertyName = "platform")]
        public string pPlatform { get; set; }

        [JsonProperty(PropertyName = "pageNo")]
        public int pPageNumber { get; set; }

        [JsonProperty(PropertyName = "pageSize")]
        public int pPageSize { get; set; }
    }
}