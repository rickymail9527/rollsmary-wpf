using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockMovementItemLstRp : BaseRp {
        [DataMember]
        public List<GetStockMovementItemLstResult> wLst { get; set; }
    }
}