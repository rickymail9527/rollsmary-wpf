using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockSalesLstRp : BaseRp {
        [DataMember]
        public List<GetStockSalesLstResult> wLst { get; set; }
    }
}