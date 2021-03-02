using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAgentSummaryCredit_OverdueCntRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYear { get; set; }
    }
}
