using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockInventoryTotalLstRp : BaseListRp {
        [DataMember]
        public List<GetStockInventoryTotalLstResult> wLst { get; set; }
    }
}