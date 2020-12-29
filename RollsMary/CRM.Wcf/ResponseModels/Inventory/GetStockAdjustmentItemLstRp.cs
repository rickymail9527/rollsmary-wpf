using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentItemLstRp : BaseListRp {
        [DataMember]
        public List<GetStockAdjustmentItemLstResult> wLst { get; set; }
    }
}