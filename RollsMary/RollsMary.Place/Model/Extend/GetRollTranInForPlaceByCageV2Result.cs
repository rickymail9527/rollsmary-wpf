using RollsMary.Share.Global;
using System.Collections.Generic;

namespace RollsMary.Place.PlaceService {
    public partial class GetRollTranInForPlaceByCageV2Result {

        public bool wShowCompanyGroup {
            get {
                if ((wIsGrpFirst ?? ' ') == 'Y' && (wIsCageFirst ?? ' ') == 'Y')
                    return true;
                else
                    return false;
            }
        }

        public bool wShowCage {
            get {
                if ((wIsGrpFirst ?? ' ') == 'N' && (wIsCageFirst ?? ' ') == 'Y')
                    return true;
                else
                    return false;
            }
        }

        public string wAgentCardCode {
            get {
                return string.Format("{0}{1}", wAgentCode_Display, wCardCode);
            }
        }

        public string wIsSmsEnabled {
            get {
                string _rtn = "N";
                if (wStatus_Place == 'C' && wStatus == 'C' && (wStatus_SMS == null || wStatus_SMS == '\0')) {
                    _rtn = "Y";
                }
                return _rtn;
            }
            set { }
        }



        public string wPhotoStrokeColor {
            get {
                string _rtn = "Transparent";
                if (!string.IsNullOrEmpty(wMDBossCName)) {
                    _rtn = "#682626";
                }
                return _rtn;
            }
            set { }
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

        private List<GetFollowTeamMember_ByAgentCodeInResult> _GetFollowTeamMember_ByAgentCodeInLst;
        public List<GetFollowTeamMember_ByAgentCodeInResult> GetFollowTeamMember_ByAgentCodeInLst {
            get {

                return _GetFollowTeamMember_ByAgentCodeInLst;
            }
            set {
                _GetFollowTeamMember_ByAgentCodeInLst = value;

            }
        }

        public string wOnSiteContactByColor {
            get {
                string _rtn = "Red";
                if (wOnSiteContactBy != null) {
                    if (wOnSiteContactBy != 0) {
                        _rtn = "Green";
                    }
                }
                return _rtn;
            }
            set { }
        }

        public string wFollowByColor {
            get {
                string _rtn = "Red";
                if (wFollowBy != null) {
                    if (wFollowBy != 0) {
                        _rtn = "Green";
                    }
                }
                return _rtn;
            }
            set { }
        }

        private string _wRowColor;
        public string wRowColor {
            get {

                return _wRowColor;
            }
            set {
                _wRowColor = value;
            }
        }

        private string _GetCheckInInfo;
        public string GetCheckInInfo {
            get {

                return _GetCheckInInfo;
            }
            set {
                _GetCheckInInfo = value;
            }
        }



        private List<GetCustWinLossTranByCompV2Result> _GetCustWinLossTranByCompV2Lst;
        public List<GetCustWinLossTranByCompV2Result> GetCustWinLossTranByCompV2Lst {
            get {

                return _GetCustWinLossTranByCompV2Lst;
            }
            set {
                _GetCustWinLossTranByCompV2Lst = value;

            }
        }

        public bool wIsEnableButton {
            //Online or Offline data
            get { return !LoginInfo.wIsOffline || wIsOfflineData == 'Y'; }
            set { }
        }





    }
}
