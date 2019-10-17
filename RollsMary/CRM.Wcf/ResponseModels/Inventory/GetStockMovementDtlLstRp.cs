using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockMovementDtlLstRp : BaseListRp {
        [DataMember]
        public List<GetStockMovementDtlLstResult> wLst { get; set; }
    }
}