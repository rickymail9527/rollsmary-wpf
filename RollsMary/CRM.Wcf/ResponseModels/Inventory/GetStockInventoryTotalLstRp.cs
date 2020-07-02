using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockInventoryTotalLstRp : BaseRp {
        [DataMember]
        public List<GetStockInventoryTotalLstResult> wLst { get; set; }
    }
}