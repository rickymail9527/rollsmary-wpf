using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockMovementItemRp : BaseListRp {
        [DataMember]
        public List<GetStockMovementItemResult> wLst { get; set; }
    }
}