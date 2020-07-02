using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockSalesRp : BaseRp {
        [DataMember]
        public List<GetStockSalesResult> wLst { get; set; }
    }
}