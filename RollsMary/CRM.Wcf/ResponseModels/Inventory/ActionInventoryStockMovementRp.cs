using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class ActionInventoryStockMovementRp : BaseListRp {
        [DataMember]
        public List<SetStockMovementResult> wLst { get; set; }
    }
}