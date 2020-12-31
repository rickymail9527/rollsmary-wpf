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

        public string _wAgentType_Display;
        public string wAgentType_Display {
            get { return _wAgentType_Display;  }
            set {
                _wAgentType_Display = value;
                RaisePropertyChanged("wAgentType_Display");
            }
        }

        public string _wLang1_Display;
        public string wLang1_Display {
            get { return _wLang1_Display; }
            set {
                _wLang1_Display = value;
                RaisePropertyChanged("wLang1_Display");
            }
        }

        public string _wSex1_Display;
        public string wSex1_Display {
            get { return _wSex1_Display; }
            set {
                _wSex1_Display = value;
                RaisePropertyChanged("wSex1_Display");
            }
        }

        public string _wInOutPeriod_Display;
        public string wInOutPeriod_Display {
            get { return _wInOutPeriod_Display; }
            set {
                _wInOutPeriod_Display = value;
                RaisePropertyChanged("wInOutPeriod_Display");
            }
        }



    }
}
