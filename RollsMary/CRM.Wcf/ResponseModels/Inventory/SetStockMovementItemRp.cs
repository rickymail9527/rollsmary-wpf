using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetStockMovementItemRp : BaseListRp {
        [DataMember]
        public List<SetStockMovementItemResult> wLst { get; set; }
    }
}