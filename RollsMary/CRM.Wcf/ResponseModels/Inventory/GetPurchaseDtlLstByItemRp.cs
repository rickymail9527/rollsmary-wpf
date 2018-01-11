using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetPurchaseDtlLstByItemRp : BaseListRp {
        [DataMember]
        public List<GetPurchaseDtlLstByItemResult> wLst { get; set; }
    }
}