using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetPurchaseByLotNoRp : BaseRp {
        [DataMember]
        public List<GetPurchaseByLotNoResult> wLst { get; set; }
    }
}