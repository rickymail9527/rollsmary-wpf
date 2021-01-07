using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockMovementDtlRp : BaseListRp {
        [DataMember]
        public List<GetStockMovementDtlResult> wLst { get; set; }
    }
}