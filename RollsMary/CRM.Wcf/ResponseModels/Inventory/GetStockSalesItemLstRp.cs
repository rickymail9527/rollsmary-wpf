using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockSalesItemLstRp : BaseListRp {
        [DataMember]
        public List<GetStockSalesItemLstResult> wLst { get; set; }
    }
}