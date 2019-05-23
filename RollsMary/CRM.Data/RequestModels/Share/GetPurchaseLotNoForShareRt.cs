using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetPurchaseLotNoForShareRt : BaseRt {
        [DataMember]
        public long? pPurchaseRid { get; set; }
    }
}
