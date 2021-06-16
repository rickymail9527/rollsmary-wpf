using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetPurchaseLstRp : BaseListRp {
        [DataMember]
       public List<GetPurchaseLstResult> wLst { get; set; }
    }
}