using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockMovementItemRp : BaseRp {
        [DataMember]
        public List<GetStockMovementItemResult> wLst { get; set; }
    }
}