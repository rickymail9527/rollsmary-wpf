using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    public class GetMD_AgentLocationDataAnalysisDtlRt : BaseRt {
        [DataMember]
        public string pYearMth { get; set; }
    }
}
