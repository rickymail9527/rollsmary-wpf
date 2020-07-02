using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockInventorySummaryLstRt : BaseRt {
        [DataMember]
        public long? pWarehouseRid { get; set; }

        [DataMember]
        public long? pItemRid { get; set; }

        [DataMember]
        public long? pCategoryRid { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLang { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pLotNo { get; set; }

        [DataMember]
        public int? pPageNum { get; set; }

        [DataMember]
        public int? pPageSize { get; set; }

        [DataMember]
        public string pHadStockGoods { get; set; }
    }
}
