using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetPurchaseDtlRp : BaseRp {
        [DataMember]
        public List<GetPurchaseDtlResult> wLst { get; set; }
    }
}