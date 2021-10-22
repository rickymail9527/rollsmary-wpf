using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAgentSummary_RollingMonthLstRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
        [DataMember]
        public string pShowSubLevel { get; set; }
        [DataMember]
        public char? pWithHiddenPlay { get; internal set; }
    }
}
