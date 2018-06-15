using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class ActionInventoryStockSalesRp : BaseListRp {
        [DataMember]
        public List<SetStockSalesResult> wLst { get; set; }
    }
}