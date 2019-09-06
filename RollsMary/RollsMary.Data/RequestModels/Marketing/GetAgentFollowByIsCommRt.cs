using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {

    [DataContract]
    public class GetAgentFollowByIsCommRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public long pTeamRID { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pIsComm { get; set; }

        [DataMember]
        public string pDeptCode { get; set; }


    }

}
