using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Models.SMS {

    public class SMSRollingModel {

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
            set { wCustWinLossStr = value; }
        }

        public string wRollingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wRolling), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode;
            }
            set { wRollingStr = value; }
        }

        public string wWrittenLang { get; set; }

        public long RowID { get; set; }
        public string wAgentCodeIn { get; set; }
        public System.Nullable<decimal> wCustWinLoss { get; set; }
        public decimal wRolling { get; set; }
        public System.Nullable<System.DateTime> wOutDateTime { get; set; }
        public System.Nullable<decimal> wCapitalCash { get; set; }
        public System.Nullable<decimal> wCapitalShare { get; set; }
        public System.Nullable<decimal> wCapitalIOU { get; set; }
        public System.Nullable<decimal> wCapitalCIOU { get; set; }
        public System.Nullable<decimal> wCapitalMIOU { get; set; }
        public string wCurrCode { get; set; }
        public System.Nullable<int> wCustWinLossCnt { get; set; }
        public System.Nullable<decimal> wCapitalAmt { get; set; }
        public string wCapitalRemark { get; set; }
        public string wLeaveRemark { get; set; }
        public string wCageCName { get; set; }
        public string wAgentCode { get; set; }


        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName, true);
            }
            set {
                __wAgentCName = value;
            }
        }


        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName, true);
            }
            set {
                __wAgentEName = value;
            }
        }
        public string wAgentNo { get; set; }
        public string wUpLvlAgentCode { get; set; }
        public System.Nullable<decimal> wCapital { get; set; }
        public System.Nullable<int> wIOUCnt { get; set; }
        public string wUsrId { get; set; }
        public string wUpdByCName { get; set; }
        public string wTelbCName { get; set; }
        public string wAgentLine { get; set; }
        public string wRemark { get; set; }

        public List<CustWinLossRemarkModel> CustWinLossRemarkList { get; set; }

        public string wCapitalRemarkString {
            get {
                string _rtn = "";
                string _sep = "";
                string _preStr = "";

                if (CustWinLossRemarkList != null && CustWinLossRemarkList.Count() > 0) {
                    if (CustWinLossRemarkList.Count() > 1)
                        _sep = "\r\n";

                    List<long> _custWinLossRID = CustWinLossRemarkList.Select(s => s.wCustWinLossTranRID).Distinct().ToList();
                    int _cnt = 0;

                    foreach (long _rid in _custWinLossRID) {
                        _preStr = Lang.global_txtCustomer_SHORT + "(" + (_cnt + 1).ToString() + ")";
                        _rtn += _sep + RemarkModelListToString(CustWinLossRemarkList.Where(w => w.wCustWinLossTranRID == _rid).ToList());
                        _cnt++;
                    }
                }

                return _rtn;
            }
            set { wCapitalRemarkString = value; }
        }

        public string wClientDetail {
            get {
                string _rtn = "";

                if (wDataList == null)
                    return _rtn;

                //List<SMSWinLossModel> _list = wDataList.Where(w => w.wEndTime == w.wRealEndTime).ToList();

                //if(wDataList.Any()) {
                //    _rtn += Lang.global_txtLeaveRemark + "\r\n";
                //}
                int _i = 1;
                foreach (var _winLoss in wDataList) {
                    string _upDownDetail = "";
                    if (_winLoss.wCustWinLoss > 0)
                        _upDownDetail = "<wtxtWin>";
                    else if (_winLoss.wCustWinLoss == 0)
                        _upDownDetail = "<wtxtDraw>";
                    else
                        _upDownDetail = "<wtxtLoss>";

                    //_rtn = _rtn + "\r\n(" + _i + "<wtxtClient>" + ") " 
                    _rtn = _rtn + "\r\n" + "<wtxtCustomer>: "
                        + _winLoss.wCustName + " " + (string.IsNullOrEmpty(wBPlayStr) ? (_winLoss.wOperateType == "EXOP" ? "" : _winLoss.wOperateTypeStr) : "") + Environment.NewLine
                        + (string.IsNullOrEmpty(_winLoss.wCapitalRemark) ? "" : "<wtxtCapital>" + "：" + _winLoss.wCapitalRemark + " " + _winLoss.wCurrCode + Environment.NewLine)
                        + (string.IsNullOrEmpty(_winLoss.wLeaveRemark) ? "" : "<wtxtExitTable>" + "：" + _winLoss.wLeaveRemark + " " + _winLoss.wCurrCode + Environment.NewLine)
                        + "<wtxtWinLoss>" + "：" + _upDownDetail
                        + (((_winLoss.wCustWinLoss == 0) ? "" : (Func.FormatAmtWithBillionString(Func.GetValueByBase(_winLoss.wCustWinLoss), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "")
                        + " " + _winLoss.wCurrCode)) + Environment.NewLine)
                        + "<wtxtPlayType> : " + (string.IsNullOrEmpty(_winLoss.wPlayType) ? "" : ("<wtxtPlayType_" + _winLoss.wPlayType + ">")) + Environment.NewLine
                        + "<wtxtRemark> : " + (_winLoss.wShowSMSRemark == 'Y' ? _winLoss.wSMSRemark : "")
                        ;
                    _i++;
                }

                return _rtn;
            }
            set { wClientDetail = value; }
        }

        public string wClientSummary {
            get {
                string _rtn = "";
                if (wDataList.Count > 1) {
                    string _upDownDetail = "";
                    if (wClientTotalWinLoss > 0)
                        _upDownDetail = "<wtxtWin>";
                    else if (wClientTotalWinLoss == 0)
                        _upDownDetail = "<wtxtDraw>";
                    else
                        _upDownDetail = "<wtxtLoss>";

                    string wCapitalRemark = "";
                    string wLeaveRemark = "";
                    if (wClientCapitalTotalDict != null) {
                        foreach (string wAmtType in wClientCapitalTotalDict.Keys) {
                            wCapitalRemark += (string.IsNullOrEmpty(wCapitalRemark) ? "" : " + ") +
                                string.Format(ConstantString.STR_AMT_FORMAT_SMS, wClientCapitalTotalDict[wAmtType]) + "<wtxtRemark_" + wAmtType + ">";
                        }
                    }
                    if (wClientLeaveTotalDict != null) {
                        foreach (string wAmtType in wClientLeaveTotalDict.Keys) {
                            string[] wAmtTypeLst = wAmtType.Split(',');
                            wLeaveRemark += (string.IsNullOrEmpty(wLeaveRemark) ? "" : " + ") +
                                "<wtxtRemarkAction_" + wAmtTypeLst[0] + ">" + string.Format(ConstantString.STR_AMT_FORMAT_SMS, wClientLeaveTotalDict[wAmtType]) + "<wtxtRemark_" + wAmtTypeLst[1] + ">";
                        }
                    }
                    _rtn = "<wtxtTableRollSummary>" + Environment.NewLine + (string.IsNullOrEmpty(wCapitalRemark) ? "" : "<wtxtCapital>" + "：" + wCapitalRemark + " " + wCurrCode + Environment.NewLine)
                        + (string.IsNullOrEmpty(wLeaveRemark) ? "" : "<wtxtExitTable>" + "：" + wLeaveRemark + " " + wCurrCode + Environment.NewLine)
                            //+ (string.IsNullOrEmpty(wLeaveRemark) ? "" : "<wtxtExitTable>" + "：" + wLeaveRemark + " " + wCurrCode + Environment.NewLine)
                            + "<wtxtWinLoss>" + "：" + _upDownDetail
                            + ((wClientTotalWinLoss == 0) ? "" : (Func.FormatAmtWithBillionString(Func.GetValueByBase(wClientTotalWinLoss), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "")
                            + " " + wCurrCode));
                }
                return _rtn;
            }
            set { wClientSummary = value; }
        }

        public decimal wClientTotalWinLoss { get; set; }

        public Dictionary<string, decimal> wClientCapitalTotalDict { get; set; }

        public Dictionary<string, decimal> wClientLeaveTotalDict { get; set; }

        public List<SMSWinLossModel> wDataList { get; set; }

        private string RemarkModelListToString(List<CustWinLossRemarkModel> pModelList) {
            string _rtn = "";
            string _currShiftRemarkStr = "";
            string _prevShiftRemarkStr = "";

            string _amtType = string.Empty;
            string _action = string.Empty;
            string _seperator = "+";

            if (pModelList.Where(q => q.wDate != null).Count() > 0) {
                List<CustWinLossRemarkModel> _prevRemarkLst = pModelList.Where(q => q.wDate != null).OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo).ToList();
                DateTime _prevShiftDate = (DateTime)_prevRemarkLst.FirstOrDefault().wDate;

                foreach (CustWinLossRemarkModel _rec in _prevRemarkLst) {
                    _amtType = (Global.OptionLst.CapitalRemarkTypeLst.Options.Where(w => w.Key == _rec.wAmtType).Select(s => s.Title).FirstOrDefault() ?? "");

                    _amtType = _amtType == "NIL" ? "" : _amtType;

                    if (_rec.wDate != _prevShiftDate) {
                        _prevShiftRemarkStr = "<" + _prevShiftRemarkStr + ">";
                        _prevShiftDate = (DateTime)_rec.wDate;
                    }
                    //_amtType = (_rec.wAmtType == Lang.emptyString) ? string.Empty : _rec.wAmtType;
                    _prevShiftRemarkStr += ((string.IsNullOrEmpty(_prevShiftRemarkStr)) ? string.Empty : _seperator) + _action + _rec.wAmt.ToString("#,##0.####") + _amtType;
                }
                _prevShiftRemarkStr = "<" + _prevShiftRemarkStr + ">";
            }

            List<CustWinLossRemarkModel> _list = pModelList.Where(q => q.wDate == null).OrderBy(o => o.wSeqNo).ToList();

            _currShiftRemarkStr = string.Empty;
            _amtType = string.Empty;
            _action = string.Empty;
            _seperator = "+";

            foreach (CustWinLossRemarkModel _rec in pModelList) {
                _amtType = (Share.Global.OptionLst.CapitalRemarkTypeLst.Options.Where(w => w.Key == _rec.wAmtType).Select(s => s.Title).FirstOrDefault() ?? "");

                if (_amtType == "NIL")
                    _amtType = "";

                _currShiftRemarkStr += ((string.IsNullOrEmpty(_currShiftRemarkStr)) ? string.Empty : _seperator) + _action + _rec.wAmt.ToString(ConstantString.STR_AMT_FORMAT) + _amtType;
            }

            if (string.IsNullOrEmpty(_prevShiftRemarkStr))
                _rtn = _currShiftRemarkStr;
            else if (string.IsNullOrEmpty(_currShiftRemarkStr))
                _rtn = _prevShiftRemarkStr;
            else {
                _rtn = _prevShiftRemarkStr + _seperator + _currShiftRemarkStr;
            }

            return _rtn;
        }

        public string wHasIOU { get; set; }

        public string wBPlayStr { get; set; }

        public decimal wOutStandingAmt { get; set; }

        public string wOperateType { get; set; }

        public string wOperateTypeStr {
            get {
                return "[" + "<wtxt" + wOperateType + ">" + "]";
            }
            set { wOperateTypeStr = value; }
        }
    }
}