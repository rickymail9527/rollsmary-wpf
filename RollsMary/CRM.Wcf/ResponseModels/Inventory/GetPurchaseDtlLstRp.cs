using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetPurchaseDtlLstRp : BaseListRp {
        [DataMember]
       public List<GetPurchaseDtlLstResult> wLst { get; set; }
    }
}