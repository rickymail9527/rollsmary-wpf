using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetStaffFollowDtlRt : BaseListRt {

        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public long pDeptRid { get; set; }

        [DataMember]
        public long pTeamRid { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }
}