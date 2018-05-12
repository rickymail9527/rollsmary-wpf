using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    public class GetFollowTeamMember_ByAgentCodeInRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pDeptCode { get; set; }
    }
}
