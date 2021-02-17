using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetStockMovementRt : BaseListRt {
        [DataMember]
        public List<GetStockMovementResult> pLst { get; set; }

    }
}