using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockMovementDtlLstByItemRp : BaseListRp {
        [DataMember]
        public List<GetStockMovementDtlLstByItemResult> wLst { get; set; }
    }
}