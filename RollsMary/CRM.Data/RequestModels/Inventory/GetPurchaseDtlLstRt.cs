using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetPurchaseDtlLstRt : BaseRt {
        [DataMember]
        public long? pPurchaseRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

    }
}
