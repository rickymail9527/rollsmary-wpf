using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetPurchaseDtlRp : BaseRp {
        [DataMember]
        public List<SetPurchaseDtlResult> wLst { get; set; }
    }
}