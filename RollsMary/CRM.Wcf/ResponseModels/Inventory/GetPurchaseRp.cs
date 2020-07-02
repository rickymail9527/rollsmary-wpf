using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetPurchaseRp : BaseRp {
        [DataMember]
        public List<GetPurchaseResult> wLst { get; set; }
    }
}