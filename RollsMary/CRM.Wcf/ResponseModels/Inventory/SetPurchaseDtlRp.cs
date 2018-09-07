using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetPurchaseDtlRp : BaseListRp {
        [DataMember]
        public List<SetPurchaseDtlResult> wLst { get; set; }
    }
}