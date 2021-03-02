using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockMovementRp : BaseListRp {
        [DataMember]
        public List<GetStockMovementResult> wLst { get; set; }
    }
}