using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetMD_AgentDataAnalysis_V2Rt : BaseRt {
        [DataMember]
        public long pUsrRid { get; set; }
        [DataMember]
        public string pYearMonth { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }
        [DataMember]
        public string pRole { get; set; }
        [DataMember]
        public long pTeamRID { get; set; }
    }
}
