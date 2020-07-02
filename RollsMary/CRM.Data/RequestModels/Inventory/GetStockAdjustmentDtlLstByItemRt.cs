using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentDtlLstByItemRt : BaseRt {
        [DataMember]
        public long? pWarehouseRid { get; set; }

        [DataMember]
        public long? pPurchaseRid { get; set; }

        [DataMember]
        public long? pItemRid { get; set; }

        [DataMember]
        public string pLang { get; set; }

        [DataMember]
        public int? pPageNum { get; set; }

        [DataMember]
        public int? pPageSize { get; set; }
    }
}
