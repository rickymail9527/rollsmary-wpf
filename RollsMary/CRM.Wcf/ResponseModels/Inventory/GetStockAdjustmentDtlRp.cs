using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentDtlRp : BaseListRp {
        [DataMember]
        public List<GetStockAdjustmentDtlResult> wLst { get; set; }
    }
}