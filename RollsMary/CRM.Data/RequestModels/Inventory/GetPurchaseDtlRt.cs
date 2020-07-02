using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetPurchaseDtlRt : BaseRt {
        [DataMember]
        public long pPurchaseRid { get; set; }
    }
}
