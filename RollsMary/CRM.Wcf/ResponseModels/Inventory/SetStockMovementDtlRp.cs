using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetStockMovementDtlRp : BaseListRp {
        [DataMember]
        public List<SetStockMovementDtlResult> wLst { get; set; }
    }
}