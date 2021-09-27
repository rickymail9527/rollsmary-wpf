using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockInventorySummaryLstRp : BaseListRp {
        [DataMember]
        public List<GetStockInventorySummaryLstResult> wLst { get; set; }
    }
}