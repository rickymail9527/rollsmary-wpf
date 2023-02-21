using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetFollowTeamMember_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetFollowTeamMember_ByAgentCodeInResult> wLst { get; set; }
    }
}