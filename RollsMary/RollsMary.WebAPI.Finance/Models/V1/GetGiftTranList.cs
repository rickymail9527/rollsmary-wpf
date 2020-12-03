using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetGiftTranListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "langCd")]
        public string pLangCd { get; set; }

        [JsonProperty(PropertyName = "giftStatus")]
        public string pGiftStatus { get; set; }


        [JsonProperty(PropertyName = "pageSize")]
        public int pPageSize { get; set; }


        [JsonProperty(PropertyName = "pageNum")]
        public int pPageNum { get; set; }
    }

    public class GetGiftTranListRp {
        private List<GiftTranListModel> _DataLst = new List<GiftTranListModel>();
        [JsonProperty(PropertyName = "dataList")]
        public List<GiftTranListModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }
    public class GiftTranListModel {
        [JsonProperty(PropertyName = "giftSummaryRID")]
        public long GiftSummaryRID { get; set; }

        [JsonProperty(PropertyName = "giftTicketRID")]
        public long GiftTicketRID { get; set; }

        [JsonProperty(PropertyName = "giftTicketAcctType")]
        public string GiftTicketAcctType { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string Name { get; set; }

        [JsonProperty(PropertyName = "giftTranNo")]
        public string GiftTranNo { get; set; }

        [JsonProperty(PropertyName = "giftStatus")]
        public string GiftStatus { get; set; }

        [JsonProperty(PropertyName = "totalCount")]
        public System.Nullable<int> TotalCount { get; set; }
    }
}