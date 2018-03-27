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

        public string wHasMDBoss {
            get {
                string _rtn = "N";
                if (!string.IsNullOrEmpty(wMDBossCName)) {
                    _rtn = "Y";
                }
                return _rtn;
            }
            set { }
        }

        public string wMDFontColor {
            get {
                string _rtn = "#c4c4c4";
                if (!string.IsNullOrEmpty(wMDBossCName)) {
                    _rtn = "#682626";
                }
                return _rtn;
            }
            set { }
        }
    }
}
