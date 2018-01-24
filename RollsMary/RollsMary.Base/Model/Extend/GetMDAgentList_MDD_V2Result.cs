using System.Collections.Generic;

namespace RollsMary.Base.BaseService {
    public partial class GetMDAgentList_MDD_V2Result {
        private List<GetFollowTeamMember_ByAgentCodeInResult> _GetFollowTeamMember_ByAgentCodeInLst;
        public List<GetFollowTeamMember_ByAgentCodeInResult> GetFollowTeamMember_ByAgentCodeInLst {
            get {

                return _GetFollowTeamMember_ByAgentCodeInLst;
            }
            set {
                _GetFollowTeamMember_ByAgentCodeInLst = value;

            }
        }
    }
}
