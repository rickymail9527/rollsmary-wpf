using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentLstRp : BaseRp {
        [DataMember]
        public List<GetStockAdjustmentLstResult> wLst { get; set; }
    }
}