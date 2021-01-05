using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetGiftDisplayItemListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "langCd")]
        public string pLangCd { get; set; }
    }

    public class GetGiftDisplayItemListRp {
        private List<GiftDisplayItemListModel> _DataLst = new List<GiftDisplayItemListModel>();
        [JsonProperty(PropertyName = "dataList")]
        public List<GiftDisplayItemListModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }
    public class GiftDisplayItemListModel {
        [JsonProperty(PropertyName = "categoryCode")]
        public string CategoryCode { get; set; }

        [JsonProperty(PropertyName = "content")]
        public string Content { get; set; }

    }
}