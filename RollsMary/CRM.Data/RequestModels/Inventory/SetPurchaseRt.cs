using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetPurchaseRt : BaseRt {
        [DataMember]
        public List<GetPurchaseResult> pLst { get; set; }

        [DataMember]
        public List<GetPurchaseDtlResult> pDtlLst { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }
    }
}