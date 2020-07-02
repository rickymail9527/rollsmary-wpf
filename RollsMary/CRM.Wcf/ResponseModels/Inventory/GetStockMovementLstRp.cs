using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockMovementLstRp : BaseRp {
        [DataMember]
        public List<GetStockMovementLstResult> wLst { get; set; }
    }
}