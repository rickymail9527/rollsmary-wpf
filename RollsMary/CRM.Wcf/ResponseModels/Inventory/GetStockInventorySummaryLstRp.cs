using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockInventorySummaryLstRp : BaseRp {
        [DataMember]
        public List<GetStockInventorySummaryLstResult> wLst { get; set; }
    }
}