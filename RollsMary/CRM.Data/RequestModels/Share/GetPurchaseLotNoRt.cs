using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetPurchaseLotNoRt : BaseRt {
        [DataMember]
        public long? pPurchaseRid { get; set; }
    }
}
