using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetStockAdjustmentDtlRp : BaseListRp {
        [DataMember]
        public List<SetStockAdjustmentDtlResult> wLst { get; set; }
    }
}