using System;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {

    public class RollingModel {
        public long RowID { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentStaffName { get; set; }

        public string wAgentType { get; set; }

        public string wCageCodeIn { get; set; }

        public string wCageName { get; set; }

        public Nullable<decimal> wCapital { get; set; }

        public string wCardCode { get; set; }

        public string wChipCode { get; set; }


        private string __wCName;
        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }

        public int wCompNo { get; set; }

        public string wCounter { get; set; }

        public string wCurrCode { get; set; }

        public Nullable<decimal> wCustWinLoss { get; set; }

        public string wCustWinLossStr {
            get {
                string _upDown = "";

                if (wCustWinLoss > 0)
                    _upDown = "<wtxtUp>";
                else if (wCustWinLoss == 0)
                    _upDown = "<wtxtLevel>";
                else
                    _upDown = "<wtxtDown>";

                return _upDown + Func.FormatAmtWithBillionString(Math.Abs(Func.GetValueByBase(wCustWinLoss)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
            }
        }

        public string wWrittenLang { get; set; }

        public DateTime wDate { get; set; }

        public Nullable<decimal> wFxRate { get; set; }

        public Nullable<DateTime> wInDateTime { get; set; }

        public string wIsCageFirst { get; set; }

        public string wIsGrpFirst { get; set; }

        public string wIsOperateTran { get; set; }

        public string wLineGrp { get; set; }

        public Nullable<decimal> wOpAmount { get; set; }

        public Nullable<decimal> wOpCapitalTemp { get; set; }

        public Nullable<int> wOpCnt { get; set; }

        public Nullable<long> wOperateTranDtlRID { get; set; }

        public Nullable<decimal> wOpRolling { get; set; }

        public string wOpStatusOperate { get; set; }

        public string wOpStatusPlace { get; set; }

        public Nullable<decimal> wOpWinLoss { get; set; }

        public Nullable<DateTime> wOutDateTime { get; set; }

        public string wPeriodCodeIn { get; set; }

        public Nullable<int> wPlaceCount { get; set; }

        public Nullable<decimal> wPlaceWinLoss { get; set; }

        public string wRefNoBPlay { get; set; }

        public string wRefNoForeign { get; set; }

        public string wRefNoOperate { get; set; }

        public string wRollCount { get; set; }

        public decimal wRolling { get; set; }

        public string wRollingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wRolling), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
            }
        }

        public Nullable<decimal> wRollingKey { get; set; }

        public string wShift { get; set; }

        public string wSort1 { get; set; }

        public string wSort2 { get; set; }

        public string wSort3 { get; set; }

        public string wStatus { get; set; }

        public string wStatus_Place { get; set; }

        public string wStatus_SMS { get; set; }

        public string wTranNo { get; set; }

        public Nullable<long> wUpdBy { get; set; }

        public Nullable<DateTime> wUpdDt { get; set; }

        public string wNewToEntrance {
            get {
                string _rtn = string.Empty;
                if (string.IsNullOrEmpty(_rtn)) {
                    _rtn = "Red";
                } else if (_rtn == "O") {
                    _rtn = "";
                } else if (_rtn == "C") {
                }
                return _rtn;
            }
        }

        public string wIsSmsEnabled {
            get {
                string _rtn = "N";
                if (wStatus_Place == "C" && wStatus == "C" && string.IsNullOrEmpty(wStatus_SMS)) {
                    _rtn = "Y";
                }
                return _rtn;
            }
            set { }
        }

        public string wAgentCardCode {
            get {
                return string.Format("{0}{1}", wAgentCode_Display, wCardCode);
            }
        }

        public bool? placeRead {
            get;
            set;
        }

        public bool? rollingKeyChange {
            get;
            set;
        }

        public string wSort1Sort2Sort3 {
            get {
                return string.Format("{0}{1}{2}", wSort1, wSort2, wSort3);
            }
        }

        public string wIsShowOperatingBtn {
            get {
                if (wIsOperateTran == "Y" && !string.IsNullOrEmpty(wOpStatusOperate)) {
                    return "Y";
                } else return "N";
            }
        }

        public string wOperateGameStatus {
            get {
                if (wOpStatusOperate == null) return "0";

                // 開始
                if ((wOpStatusOperate == "2" && wOpStatusPlace == "2") ||
                     wOpStatusOperate == "5" ||
                    ((wOpStatusOperate == "3" || wOpStatusOperate == "4" || wOpStatusOperate == "6") && wOpStatusPlace == "1")) {
                    return "1";
                } //取消
                else if ((wOpStatusOperate == "4" && wOpStatusPlace == "2") || wOpStatusOperate == "9") {
                    return "3";
                } // 離場
                else if ((wOpStatusOperate == "6" && wOpStatusPlace == "2") || wOpStatusOperate == "10") {
                    return "4";
                } // 結算
                else if (wOpStatusOperate == "11") {
                    return "5";
                } else { // 停止
                    return "2";
                }
            }
        }

        public string wOperatePlaceFollow {
            get {
                return (wOpStatusOperate != "1" && wOpStatusPlace == "1") ? "Y" : "N";
            }
        }

        public bool wShowCompanyGroup {
            get {
                if (wIsGrpFirst == "Y" && wIsCageFirst == "Y")
                    return true;
                else
                    return false;
            }
        }

        public bool wShowCage {
            get {
                if (wIsGrpFirst == "N" && wIsCageFirst == "Y")
                    return true;
                else
                    return false;
            }
        }
    }
}