using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetPurchaseDtlRt : BaseRt {
        [DataMember]
        public List<GetPurchaseDtlResult> pLst { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }
    }
}