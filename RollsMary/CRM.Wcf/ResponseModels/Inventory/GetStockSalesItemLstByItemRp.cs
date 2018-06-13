using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockSalesItemLstByItemRp : BaseListRp {
        [DataMember]
        public List<GetStockSalesItemLstByItemResult> wLst { get; set; }
    }
}