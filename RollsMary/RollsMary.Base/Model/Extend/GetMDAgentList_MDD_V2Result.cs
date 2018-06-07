using System.Collections.ObjectModel;

namespace RollsMary.Base.BaseService {
    public partial class GetMDAgentList_MDD_V2Result {
        private ObservableCollection<GetFollowTeamMember_ByAgentCodeInResult> _GetFollowTeamMember_ByAgentCodeInLst;
        public ObservableCollection<GetFollowTeamMember_ByAgentCodeInResult> GetFollowTeamMember_ByAgentCodeInLst {
            get { return _GetFollowTeamMember_ByAgentCodeInLst; }
            set {
                if (GetFollowTeamMember_ByAgentCodeInLst == value) return;
                _GetFollowTeamMember_ByAgentCodeInLst = value;
                RaisePropertyChanged("GetFollowTeamMember_ByAgentCodeInLst");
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


        public string wRollingAndLastRolling {
            get {
                return wCurrTtlRolling + " | " + wTtlRolling_last;
            }
            set { }
        }


    }
}
