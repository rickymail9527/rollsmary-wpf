using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentRp : BaseListRp {
        [DataMember]
        public List<GetStockAdjustmentResult> wLst { get; set; }
    }
}