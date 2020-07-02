using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockMovementRp : BaseRp {
        [DataMember]
        public List<GetStockMovementResult> wLst { get; set; }
    }
}