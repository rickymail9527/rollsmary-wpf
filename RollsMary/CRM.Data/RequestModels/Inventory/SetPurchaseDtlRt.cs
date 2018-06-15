using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetPurchaseDtlRt : BaseListRt {
        [DataMember]
        public List<GetPurchaseDtlResult> pLst { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }

    }
}