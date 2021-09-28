using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class GetCustSummaryRt {
        [JsonProperty(PropertyName = "searchStr")]
        public string pSearchStr { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "customerRid")]
        public long pCustomerRid { get; set; }

        [JsonProperty(PropertyName = "upLevelCustomerRid")]
        public long pUpLvlCustomerRid { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char pStatus { get; set; }

        [JsonProperty(PropertyName = "pageNo")]
        public int pPageNumber { get; set; }

        [JsonProperty(PropertyName = "pageSize")]
        public int pPageSize { get; set; }
    }
}