using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetStockAdjustmentRt : BaseListRt {
        [DataMember]
        public List<GetStockAdjustmentResult> pLst { get; set; }
    }
}