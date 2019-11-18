using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentDtlLstByItemRp : BaseListRp {
        [DataMember]
        public List<GetStockAdjustmentDtlLstByItemResult> wLst { get; set; }
    }
}