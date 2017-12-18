using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetMDTeamAnalysisRt : BaseListRt {

        [DataMember]
        public long? pUsrRid { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pTabType { get; set; }

        [DataMember]
        public string pRole { get; set; }

        [DataMember]
        public long pTeamRID { get; set; }
    }
}
