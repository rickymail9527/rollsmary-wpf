using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    public class GetMD_AgentLocationDataAnalysisRt : BaseRt {
        [DataMember]
        public string pGroupType { get; set; }

        [DataMember]
        public string pYearMth { get; set; }
    }
}
