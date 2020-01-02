using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockInventoryLstRp : BaseListRp {
        [DataMember]
        public List<GetStockInventoryLstResult> wLst { get; set; }
    }
}