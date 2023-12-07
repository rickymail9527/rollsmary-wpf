using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentItemRp : BaseListRp {
        [DataMember]
        public List<GetStockAdjustmentItemResult> wLst { get; set; }
    }
}