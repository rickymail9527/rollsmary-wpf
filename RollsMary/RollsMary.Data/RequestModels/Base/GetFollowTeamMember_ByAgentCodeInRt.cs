using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    public class GetFollowTeamMember_ByAgentCodeInRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pDeptCode { get; set; }
    }
}
