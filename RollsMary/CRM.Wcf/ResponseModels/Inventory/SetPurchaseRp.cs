using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetPurchaseRp : BaseRp {
        [DataMember]
        public List<SetPurchaseResult> wLst { get; set; }
    }
}