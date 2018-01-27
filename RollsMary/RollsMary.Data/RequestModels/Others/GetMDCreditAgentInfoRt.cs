using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetMDCreditAgentInfoRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public long pDeptRid { get; set; }

        [DataMember]
        public long pTeamRid { get; set; }

        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public char pIsCurMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

    }
}
