using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class ActionInventoryStockAdjustmentRp : BaseListRp {
        [DataMember]
        public List<SetStockAdjustmentResult> wLst { get; set; }
    }
}