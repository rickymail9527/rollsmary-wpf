using System;
using System.Collections.Generic;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {

    public class SMSRollTranExpiredHoldModel {

        public string wAgentCode_Display { get; set; }

        public string wAgentCodeIn { get; set; }


        private string __wCName;

        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }



        private string __wNickName;
        public string wNickName {
            get {
                return Utils.GetSMSMaskClientName(__wNickName);
            }
            set {
                __wNickName = value;
            }
        }
        public string wAccountType { get; set; }

        public string wLevelType { get; set; }

        public string wCRMAgentIdentity { get; set; }

        public System.Nullable<System.DateTime> wOutDateTime { get; set; }

        public string wCurrCode { get; set; }

        public string wChipCode { get; set; }

        public System.Nullable<decimal> wRollingKey { get; set; }

        public decimal wRolling { get; set; }

        public decimal wWinLoss { get; set; }

        public string wAgentWrittenLang { get; set; }

        public int wRollTranDtlCount { get; set; }

        public string wRollingKeyStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wRollingKey), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
            set { wRollingKeyStr = value; }
        }

        public string wOutDateTimeStr {
            get {
                if (wOutDateTime == null)
                    return "";
                return Func.ConvertDateFormat(((DateTime)wOutDateTime), ConstantString.STR_DATEMINUTE, "Y");
            }
            set { wOutDateTimeStr = value; }
        }

        public string wRollingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wRolling), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
            }
            set { wRollingStr = value; }
        }

        public string wWinLossStr {
            get {
                string _upDown = "";
                if (wWinLoss > 0)
                    _upDown = "<wtxtWin>";
                else if (wWinLoss == 0)
                    _upDown = "<wtxtDraw>";
                else
                    _upDown = "<wtxtLoss>";

                return _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(wWinLoss), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "");
            }
            set { wWinLossStr = value; }
        }

        public string wCompCName { get; set; }

        public string wCompEName { get; set; }

        public string wUpdByCName { get; set; }

        public string wLineGrpCompCName { get; set; }

        public string wLineGrpCompEName { get; set; }

        public List<SMSAgentFollowModel> wSMSAgentFollowList { get; set; }

        public string wSMSAgentFollowStr {
            get {
                string _rtnStr = "";

                if (wSMSAgentFollowList.Count > 0) {
                    _rtnStr += Environment.NewLine + "跟進組別/人員 : ";

                    foreach (var _af in wSMSAgentFollowList) {
                        if (_af.wIsMainInCharge == 'Y') {
                            _rtnStr += Environment.NewLine + string.Format("{0} - {1} - {2}{3}{4}",
                                "[" + _af.wDeptCName,
                                _af.wTeamName,
                                _af.wCName,
                                (_af.wIsMainInCharge == 'Y' ? " (主)" : ""),
                                "](user://" + _af.wUsrId + ")"
                                );
                        }
                    }

                    _rtnStr += " \r\n";
                }

                return _rtnStr;
            }

            set { wSMSAgentFollowStr = value; }
        }

        public List<SMSAgentAuthModel> wSMSAgentAuthLst { get; set; }


        public string wSMSAgentAuthStr {
            get {
                string _rtnStr = "";
                int _count = 0;

                if (wSMSAgentAuthLst.Count > 0) {
                    _rtnStr += Environment.NewLine + "幕後老闆 : ";

                    foreach (var _auth in wSMSAgentAuthLst) {
                        if (_count > 0)
                            _rtnStr += ", ";
                        _rtnStr += _auth.wCName + (string.IsNullOrEmpty(_auth.wNickName) ? "" : " - " + _auth.wNickName);
                        _count++;
                    }
                }

                return _rtnStr;
            }

            set { wSMSAgentAuthStr = value; }
        }

        public string wCRMAgentIdentityStr {
            get {
                //var _rtnStr = string.IsNullOrEmpty(wAgentType) ? "" : "<wtxtCustAgentType_" + wAgentType + ">";
                return "<wtxtCRMAgentIdentity_" + wCRMAgentIdentity + ">";
            }
            set { wCRMAgentIdentityStr = value; }
        }

        //public string wOnSiteUsrId { get; set; }
        //public string wOnSiteUsrCName { get; set; }
        //public DateTime wOnSiteContactDatetime { get; set; }
        //public string wFollowUsrId { get; set; }
        //public string wFollowUsrCName { get; set; }
        //public DateTime wFollowContactDatetime { get; set; }
        //public string wFollowTeam { get; set; }
        //public string wOnSiteContactDatetimeStr {
        //    get {
        //        if (wOnSiteContactDatetime == null || wOnSiteContactDatetime == DateTime.MinValue)
        //            return "";
        //        return Func.ConvertDateFormat(((DateTime)wOnSiteContactDatetime), ConstantString.STR_DATEMINUTE, "Y");
        //    }
        //    set { wOnSiteContactDatetimeStr = value; }
        //}
        //public string wFollowContactDatetimeStr {
        //    get {
        //        if (wFollowContactDatetime == null || wFollowContactDatetime == DateTime.MinValue)
        //            return "";
        //        return Func.ConvertDateFormat(((DateTime)wFollowContactDatetime), ConstantString.STR_DATEMINUTE, "Y");
        //    }
        //    set { wFollowContactDatetimeStr = value; }
        //}
    }
}
