using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetStockSalesRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public List<GetStockSalesResult> pLst { get; set; }
    }
}