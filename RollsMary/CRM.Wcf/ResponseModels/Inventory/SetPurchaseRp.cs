using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetPurchaseRp : BaseListRp {
        [DataMember]
        public List<SetPurchaseResult> wLst { get; set; }
    }
}