using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentSummary_RollingAmtRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pPlayMethod { get; set; }

        [DataMember]
        public string pShowSubLevel { get; set; }

        [DataMember]
        public string pIncludeProgramRolling { get; set; }
        [DataMember]
        public char? pWithHiddenPlay { get; set; }


    }
}