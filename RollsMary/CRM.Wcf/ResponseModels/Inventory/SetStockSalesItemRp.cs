using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetStockSalesItemRp : BaseListRp {
        [DataMember]
        public List<SetStockSalesItemResult> wLst { get; set; }
    }
}