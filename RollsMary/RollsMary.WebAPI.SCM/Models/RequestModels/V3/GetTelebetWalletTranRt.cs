using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class GetTelebetWalletTranRt {
        [JsonProperty(PropertyName = "agentLoginId")]
        public string pAgentCode { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "fromDate")]
        public System.DateTime? pFDate { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public System.DateTime? pTDate { get; set; }
        //2023-08-14 Osborn add, 雙錢包查詢條件增加遊戲類型
        [JsonProperty(PropertyName = "gameTypeCd")]
        public string pGameType { get; set; }

        [JsonProperty(PropertyName = "pageNo")]
        public int pPageNumber { get; set; }

        [JsonProperty(PropertyName = "pageSize")]
        public int pPageSize { get; set; }
    }
}
