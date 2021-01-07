using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {

    public class SMSTableRollModel {

        public string wAgentString {
            get {
                string _rtn = string.Empty;
                //Example, AA1 -> AA21 -> AA318
                //For AA318, Show 001組 318, ie, take AA318
                //For AA21 , Show 你的下線 001組 318 陳小明, ie, take AA318
                //For AA1  , Show 你的下線 001組 21 王大文 318 陳小明, ie, take AA21, AA318
                int _displaySmsLevel = Math.Max(1, wSMSLevel - 1);
                List<AgentModel> _workingLst = wAgentList.Take(_displaySmsLevel).Reverse().ToList();

                for (int i = 1; i < _displaySmsLevel; i++) {
                    if (_workingLst[i].wGroupNo == _workingLst[i - 1].wGroupNo || string.IsNullOrEmpty(_workingLst[i].wGroupNo)) {
                        _workingLst[i].wUseCode = _workingLst[i].wAgentNo + " " + _workingLst[i].wCName;
                    }
                }

                _rtn = string.Join(" ", _workingLst.Select(q => q.wUseCode).ToArray());
                return _rtn;
            }
        }

        public int wSMSLevel { get; set; }

        public string wCageName { get; set; }

        public List<AgentModel> wAgentList { get; set; }

        public List<IOUModel> wIOUList { get; set; }

        public string wIOUBody {
            get {
                string _rtn = string.Empty;

                bool _singleDate = wIOUList.Select(q => q.wCurDateTime.ToString(ConstantString.STR_DATE)).Distinct().Count() == 1;
                bool _singleUpdBy = wIOUList.Select(q => q.wUpdBy).Distinct().Count() == 1;
                string _authBy = string.Empty;

                foreach (IOUModel _iou in wIOUList) {
                    _authBy = string.Empty;
                    if (_iou.wAuthBy != null && _iou.wAuthBy != 0) {
                        _authBy = "<wtxtAuthCName>" + ": " + _iou.wAuthBy + " " + _iou.wAuthCName + Environment.NewLine;
                    }

                    string _returnType = "";
                    foreach (RollsMary.Share.Models.Option _op in RollsMary.Share.Global.OptionLst.IOUReturnTypeOptLst.Options) {
                        if (_op.Key == _iou.wReturnType)
                            _returnType = _op.Key;
                    }

                    _rtn += string.Format("{0}: {1}\r\n- {2}: +{3}\r\n  {4}: {5}\r\n",
                        "<wtxtSettleMan>", _iou.wBorrower, _returnType, Func.FormatAmtWithBillionString((_iou.wAmount ?? 0) / 10000, wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " " + _iou.wCurrCode,
                        "<wtxtRefNo>", _iou.wRefNo);

                    if (!_singleUpdBy) {
                        _rtn += string.Format("  {0}: {1}\r\n", "<wtxtUpdByCName>", _iou.wUsrID + " " + _iou.wUserName);
                    }

                    _rtn += _authBy;
                }

                if (_singleUpdBy)
                    _rtn += string.Format("{0}: {1}\r\n", "<wtxtUpdByCName>", wIOUList.Select(q => q.wUsrID).Distinct().FirstOrDefault() + " " + wIOUList.Select(q => q.wUserName).Distinct().FirstOrDefault());
                return _rtn;
            }
        }

        public bool wIsDirectlyInvolved { get; set; }

        private string __wUpBody = "";

        public string wUpBody {
            get {
                string _rtn = __wUpBody;
                if (wIsDirectlyInvolved) {
                    if (wLocationGrp == "mac01") {
                        _rtn += "<wtxtUpLvTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUMacauOutstandingHKDAgent), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine + Environment.NewLine;
                        _rtn += wLocationCName + "<wtxtUpLvLineTotalM>" + "<wtxtWithDownLv>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUMacauOutstandingHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUPenalty != 0)
                            _rtn += "<wtxtPenaltyTtl>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUPenalty), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wFreezeAmtHKD != 0)
                            _rtn += "<wtxtIOUFreeze>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wFreezeAmtHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUGlobalOutstandingCashHKD != 0)
                            _rtn += "<wtxtPersonal>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUGlobalOutstandingCashHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wSIOUGlobalOutstandingYellowHKD != 0)
                            _rtn += "<wtxtOperating>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wSIOUGlobalOutstandingYellowHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUForeignOutstandingHKD != 0)
                            _rtn += "<wtxtForeign>" + "<wtxtSMSCage>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUForeignOutstandingHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wSIOUGlobalOutstandingForeignHKD != 0)
                            _rtn += "<wtxtForeign>" + "<wtxtSMSPoint>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wSIOUGlobalOutstandingForeignHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;
                    } else {
                        _rtn = "";

                        _rtn = string.Join(String.Empty, wIOULocalOutstandingAgentStr
                                    .Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)
                                    .Select(s => s.Split(','))
                                    .Select(s => new { wCurrCode = s[0], wAmount = Convert.ToDecimal(s[1]) })
                                    .Select(s => wLocationCName + "<wtxtUpLvTotalM>" + ": "
                                        + Func.FormatAmtWithBillionString(Func.GetValueByBase(s.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " "
                                        + Environment.NewLine).ToList()) + Environment.NewLine;

                        //Multi Marker Total Up
                        _rtn += string.Join(String.Empty, wIOULocalOutstandingStr
                                    .Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)
                                    .Select(s => s.Split(','))
                                    .Select(s => new { wCurrCode = s[0], wAmount = Convert.ToDecimal(s[1]) })
                                    .Select(s => wLocationCName + "<wtxtUpLvLineTotalM>" + "<wtxtWithDownLv>" + ": "
                                        + Func.FormatAmtWithBillionString(Func.GetValueByBase(s.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " "
                                        + s.wCurrCode + " " + Environment.NewLine).ToList());

                        _rtn += "<wtxtLocationOptMacau>" + "<wtxtUpLvLineTotalM>" + "<wtxtWithDownLv>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUMacauOutstandingHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUPenalty != 0)
                            _rtn += "<wtxtPenaltyTtl>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUPenalty), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wFreezeAmtHKD != 0)
                            _rtn += "<wtxtIOUFreeze>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wFreezeAmtHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUGlobalOutstandingCashHKD != 0)
                            _rtn += "<wtxtPersonal>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUGlobalOutstandingCashHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wSIOUGlobalOutstandingYellowHKD != 0)
                            _rtn += "<wtxtOperating>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wSIOUGlobalOutstandingYellowHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUForeignOutstandingHKD != 0)
                            _rtn += "<wtxtForeign>" + "<wtxtSMSCage>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUForeignOutstandingHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wSIOUGlobalOutstandingForeignHKD != 0)
                            _rtn += "<wtxtForeign>" + "<wtxtSMSPoint>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wSIOUGlobalOutstandingForeignHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;
                    }

                    _rtn += "<wtxtTtlOutStanding>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase((((wIOUMacauOutstandingHKD + wIOUGlobalOutstandingCashHKD + wSIOUGlobalOutstandingYellowHKD +
                        wSIOUGlobalOutstandingForeignHKD + wIOUForeignOutstandingHKD) - wFreezeAmtHKD))), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " HKD";

                    //_messageUpBody = _rtn;
                } else if (wIsShareGrp != 'Y' && ((wExculeAgent.Contains(wLineGrp) == false) || (wExculeAgent.Contains(wLineGrp) == true && wAgentLevel != 1 && wAgentLevel != 2))) {
                    string _group = "<wtxtGroup>";
                    if (wAgentLevel != 1)
                        _group = "";
                    if (wLocationGrp == "mac01") {
                        _rtn = Environment.NewLine + wAgentCode + _group + Environment.NewLine + wLocationCName + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUMacauOutstandingHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUPenalty != 0)
                            _rtn += "<wtxtPenaltyTtl>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUPenalty), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wFreezeAmtHKD != 0)
                            _rtn += "<wtxtIOUFreeze>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wFreezeAmtHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUGlobalOutstandingCashHKD != 0)
                            _rtn += "<wtxtPersonal>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUGlobalOutstandingCashHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wSIOUGlobalOutstandingYellowHKD != 0)
                            _rtn += "<wtxtOperating>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wSIOUGlobalOutstandingYellowHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUForeignOutstandingHKD != 0)
                            _rtn += "<wtxtForeign>" + "<wtxtSMSCage>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUForeignOutstandingHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wSIOUGlobalOutstandingForeignHKD != 0)
                            _rtn += "<wtxtForeign>" + "<wtxtSMSPoint>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wSIOUGlobalOutstandingForeignHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;
                    } else {
                        _rtn = Environment.NewLine + wAgentCode + _group + Environment.NewLine;
                        //Multi Markert Ttl

                        _rtn += string.Join(String.Empty, wIOULocalOutstandingAgentStr
                                    .Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)
                                    .Select(s => s.Split(','))
                                    .Select(s => new { wCurrCode = s[0], wAmount = Convert.ToDecimal(s[1]) })
                                    .Select(s => wLocationCName
                                        + "<wtxtUpLvTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(s.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                                        + " " + wCurrCode
                                        + Environment.NewLine) + Environment.NewLine);

                        //Multi Marker Total Up
                        _rtn += string.Join(String.Empty, wIOULocalOutstandingStr
                                    .Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)
                                    .Select(s => s.Split(','))
                                    .Select(s => new { wCurrCode = s[0], wAmount = Convert.ToDecimal(s[1]) })
                                    .Select(s => wLocationCName
                                        + "<wtxtUpLvLineTotalM>" + ": "
                                        + Func.FormatAmtWithBillionString(Func.GetValueByBase(s.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')
                                        + " " + s.wCurrCode + Environment.NewLine));

                        _rtn += "<wtxtLocationOptMacau>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUMacauOutstandingHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUPenalty != 0)
                            _rtn += "<wtxtPenaltyTtl>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUPenalty), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wFreezeAmtHKD != 0)
                            _rtn += "<wtxtIOUFreeze>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wFreezeAmtHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUGlobalOutstandingCashHKD != 0)
                            _rtn += "<wtxtPersonal>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUGlobalOutstandingCashHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wSIOUGlobalOutstandingYellowHKD != 0)
                            _rtn += "<wtxtOperating>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wSIOUGlobalOutstandingYellowHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wIOUForeignOutstandingHKD != 0)
                            _rtn += "<wtxtForeign>" + "<wtxtSMSCage>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wIOUForeignOutstandingHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;

                        if (wSIOUGlobalOutstandingForeignHKD != 0)
                            _rtn += "<wtxtForeign>" + "<wtxtSMSPoint>" + "<wtxtUpLvLineTotalM>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(wSIOUGlobalOutstandingForeignHKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + Environment.NewLine;
                    }

                    _rtn += "<wtxtTtlOutStanding>" + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase((((wIOUMacauOutstandingHKD + wIOUGlobalOutstandingCashHKD + wSIOUGlobalOutstandingYellowHKD +
                        wSIOUGlobalOutstandingForeignHKD + wIOUForeignOutstandingHKD) - wFreezeAmtHKD))), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + " HKD";
                }
                return _rtn;
            }
            set { __wUpBody = value; }
        }

        public string wExculeAgent { get; set; }

        //public string wUpBody {
        //}

        //        foreach (spqGetSMSLineIOUOutstanding_Result _data in _dataLst) {
        //                _message = appendToLine(removeLine(tbMessage.Text, 1), _messageIOUHeader + Environment.NewLine + _messageIOUBody + _messageUpBody, 1);
        //            }
        //            if (_data.wIsShareGrp != "Y") {
        //                eSMS _dataUpLv = new eSMS() {
        //                    wCompNo = AcsShared.LoginInfo.wCompNo,
        //                    wCageCodeIn = AcsShared.LoginInfo.wCageCodeIn,
        //                    wLineGrp = AcsShared.LoginInfo.wLineGrp,
        //                    wDate = DateTime.UtcNow.AddHours(8),
        //                    wCurDateTime = DateTime.UtcNow.AddHours(8),
        //                    wMessage = _message + Environment.NewLine + Lang.txtSMSPressReply,
        //                    wSendGrp = _data.wAgentCodeIn + ";" + (_data.wAgentCodeIn == _agent.wAgentCodeIn ? tbExtraNumber.Text : ""),
        //                    wSendDateTime = DateTime.UtcNow.AddHours(8),
        //                    wShift = AcsShared.LoginInfo.wInputShift,
        //                    wType = __SmsTemplateType.ToString(),
        //                    wStatus = ACTIONDID,
        //                    wAgentLevel = (short)(_data.wAgentLevel),
        //                    wIsSentUpLvl = (chkSendUpLevel.IsChecked ?? false) ? "Y" : "N",
        //                    wBatchNo = __batchNo,
        //                    wReferRid = ((vwRollTran)DataContext).RowID,
        //                    wUpdBy = __pUpdateUserRid,
        //                    wUpdDt = DateTime.UtcNow.AddHours(8)
        //                };
        //                ddsSMS.DataView.Add(_dataUpLv);
        //            }
        //            i++;

        //    }

        public string wAgentCode { get; set; }
        public string wGroupNo { get; set; }
        public string wAgentNo { get; set; }


        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }
        public System.Nullable<char> wIsShareGrp { get; set; }
        public System.Nullable<char> wSmsSingleRoom { get; set; }
        public string wLineGrp { get; set; }
        public string wAgentCodeIn { get; set; }
        public string wGroupType { get; set; }
        public System.Nullable<int> wAgentLevel { get; set; }
        public string wAgentCode_Display { get; set; }
        public string wWrittenLang { get; set; }
        public string wCurrCode { get; set; }
        public string wLocationGrp { get; set; }
        public string wLocationCName { get; set; }
        public string wLocationEName { get; set; }
        public string wIOUType { get; set; }
        public string wType { get; set; }
        public decimal wIOUPenalty { get; set; }
        public decimal wIOULocalOutstandingSole { get; set; }
        public decimal wIOULocalOutstandingSoleLine { get; set; }
        public decimal wIOULocalOutstandingAgent { get; set; }
        public decimal wIOUGlobalOutstandingHKDSole { get; set; }
        public decimal wIOUMacauOutstandingHKDSole { get; set; }
        public decimal wIOUMacauOutstandingHKDSoleLine { get; set; }
        public decimal wIOUMacauOutstandingHKDAgent { get; set; }
        public decimal wIOUForeignOutstandingHKDSole { get; set; }
        public System.Nullable<decimal> wIOUForeignOutstandingHKDSoleLine { get; set; }
        public decimal wIOUForeignOutstandingHKDAgent { get; set; }
        public decimal wIOULocalOutstanding { get; set; }
        public decimal wIOUGlobalOutstandingHKD { get; set; }
        public decimal wIOUMacauOutstandingHKD { get; set; }
        public decimal wIOUForeignOutstandingHKD { get; set; }
        public decimal wIOULocalOutstandingCashSole { get; set; }
        public decimal wIOUGlobalOutstandingCashHKDSole { get; set; }
        public System.Nullable<decimal> wIOUGlobalOutstandingCashHKDSoleLine { get; set; }
        public decimal wIOUGlobalOutstandingCashHKDAgent { get; set; }
        public decimal wIOULocalOutstandingCash { get; set; }
        public decimal wIOUGlobalOutstandingCashHKD { get; set; }
        public decimal wSIOULocalOutstandingYellowSole { get; set; }
        public decimal wSIOUGlobalOutstandingYellowHKDSole { get; set; }
        public System.Nullable<decimal> wSIOUGlobalOutstandingYellowHKDSoleLine { get; set; }
        public decimal wSIOUGlobalOutstandingYellowHKDAgent { get; set; }
        public decimal wSIOULocalOutstandingYellow { get; set; }
        public decimal wSIOUGlobalOutstandingYellowHKD { get; set; }
        public decimal wSIOULocalOutstandingForeignSole { get; set; }
        public decimal wSIOUGlobalOutstandingForeignHKDSole { get; set; }
        public System.Nullable<decimal> wSIOUGlobalOutstandingForeignHKDSoleLine { get; set; }
        public decimal wSIOUGlobalOutstandingForeignHKDAgent { get; set; }
        public decimal wSIOULocalOutstandingForeign { get; set; }
        public decimal wSIOUGlobalOutstandingForeignHKD { get; set; }
        public decimal wFreezeAmtSole { get; set; }
        public decimal wFreezeGlobalAmtSole { get; set; }
        public decimal wFreezeAmtHKDSole { get; set; }
        public decimal wFreezeGlobalAmtHKDSole { get; set; }
        public decimal wFreezeAmt { get; set; }
        public decimal wFreezeGlobalAmt { get; set; }
        public decimal wFreezeAmtHKD { get; set; }
        public decimal wFreezeGlobalAmtHKD { get; set; }
        public decimal wFreezeAmtAgent { get; set; }
        public decimal wFreezeGlobalAmtAgent { get; set; }
        public decimal wFreezeAmtHKDAgent { get; set; }
        public decimal wFreezeGlobalAmtHKDAgent { get; set; }
        public decimal wFreezeAmtSoleLine { get; set; }
        public decimal wFreezeGlobalAmtSoleLine { get; set; }
        public decimal wFreezeAmtHKDSoleLine { get; set; }
        public decimal wFreezeGlobalAmtHKDSoleLine { get; set; }
        public string wIOULocalOutstandingSoleStr { get; set; }
        public string wIOULocalOutstandingAgentStr { get; set; }
        public string wIOULocalOutstandingStr { get; set; }
        public string wBPlayRefNo { get; set; }
        public string wBPlayAgentPortionStr { get; set; }
        public string wBPlayCompAgentPortionStr { get; set; }
        public string wBPlayIsSecretPlay { get; set; }
        public string wRemark { get; set; }
    }
}