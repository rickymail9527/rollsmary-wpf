using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class GetTelebetCreditTranRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "upLvlCustomerRid")]
        public long pUpLvlCustomerRid { get; set; }

        [JsonProperty(PropertyName = "telbCustomerID")]
        public string pTelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "telbCreditType")]
        public string pTelbCreditType { get; set; }

        [JsonProperty(PropertyName = "actionType")]
        public string pActionType { get; set; }

        [JsonProperty(PropertyName = "fromDate")]
        public DateTime pFromDate { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public DateTime pToDate { get; set; }

        [JsonProperty(PropertyName = "platform")]
        public string pPlatform { get; set; }

        [JsonProperty(PropertyName = "pageNo")]
        public int pPageNo { get; set; }

        [JsonProperty(PropertyName = "pageSize")]
        public int pPageSize { get; set; }
    }
}