using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetPurchaseRp : BaseListRp {
        [DataMember]
        public List<GetPurchaseResult> wLst { get; set; }
    }
}