using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetFollowTeamMember_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetFollowTeamMember_ByAgentCodeInResult> wLst { get; set; }
    }
}