using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetPurchaseRt : BaseListRt {
        [DataMember]
        public List<GetPurchaseResult> pLst { get; set; }

        [DataMember]
        public List<GetPurchaseDtlResult> pDtlLst { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }

    }
}