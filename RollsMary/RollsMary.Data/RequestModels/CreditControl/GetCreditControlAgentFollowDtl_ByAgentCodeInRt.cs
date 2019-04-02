using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {
    [DataContract]
    public class GetCreditControlAgentFollowDtl_ByAgentCodeInRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }
}
