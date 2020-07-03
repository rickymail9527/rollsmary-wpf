using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetCashTransferRefundCountRt : BaseRt {

        [DataMember]
        public string[] pStatusKeys { get; set; }
    }
}
