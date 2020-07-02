using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockSalesItemLstRp : BaseRp {
        [DataMember]
        public List<GetStockSalesItemLstResult> wLst { get; set; }
    }
}