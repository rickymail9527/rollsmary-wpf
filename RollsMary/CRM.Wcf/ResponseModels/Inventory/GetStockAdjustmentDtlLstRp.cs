using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentDtlLstRp : BaseRp {
        [DataMember]
        public List<GetStockAdjustmentDtlLstResult> wLst { get; set; }
    }
}