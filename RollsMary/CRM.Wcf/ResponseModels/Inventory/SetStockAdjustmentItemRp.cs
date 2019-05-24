using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetStockAdjustmentItemRp : BaseListRp {
        [DataMember]
        public List<SetStockAdjustmentItemResult> wLst { get; set; }
    }
}