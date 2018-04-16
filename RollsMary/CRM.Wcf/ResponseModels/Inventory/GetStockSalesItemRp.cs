using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockSalesItemRp : BaseListRp {
        [DataMember]
        public List<GetStockSalesItemResult> wLst { get; set; }
    }
}