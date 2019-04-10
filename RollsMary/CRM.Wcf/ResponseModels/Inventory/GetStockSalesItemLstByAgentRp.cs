using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockSalesItemLstByAgentRp : BaseListRp {
        [DataMember]
        public List<GetStockSalesItemLstByAgentResult> wLst { get; set; }
    }
}