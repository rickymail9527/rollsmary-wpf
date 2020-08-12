using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Models.SMS {

    public class SMSCentreModel {
        public string wIsUpAgent { get; set; }

        public Dictionary<string, decimal> wStoreAmtDict { get; set; }

        public Dictionary<string, decimal> wStoreChangeAmtDict { get; set; }

        public Dictionary<string, decimal> wChipIAmtDict { get; set; }

        public Dictionary<string, decimal> wCapitalFAmtDict { get; set; }

        public Dictionary<string, decimal> wCapitalMAmtDict { get; set; }

        public Dictionary<string, decimal> wCapitalSAmtDict { get; set; }

        public Dictionary<string, decimal> wCapitalCAmtDict { get; set; }

        public Dictionary<string, decimal> wCapitalHAmtDict { get; set; }

        public Dictionary<string, decimal> wCapitalOAmtDict { get; set; }

        public Dictionary<string, decimal> wCapitalGAmtDict { get; set; }

        public string wHasIOU { get; set; }

        //std
        public string wAgentCName { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentEName { get; set; }

        public string wAgentLine { get; set; }

        public string wAuthByCName { get; set; }

        public string wAuthByUsrId { get; set; }

        public string wBPlayAgentPortionStr { get; set; }
        public char wBPlayIsSecretPlay { get; set; }
        public string wBPlayRefNo { get; set; }
        public Nullable<long> wUpdBy { get; set; }

        public string wUpdByCName { get; set; }

        public Nullable<DateTime> wUpdDt { get; set; }

        public string wUsrId { get; set; }

        private bool _needReverseAction;
        private string _wWrittenLang;

        public string wWrittenLang { get { return _wWrittenLang; } set { _wWrittenLang = value; _needReverseAction = _wWrittenLang.Equals(AgentWrittenLang.JPN); } }

        public DateTime wCurDateTime { get; set; }

        public string wDepositor { get; set; }

        public string wRemark { get; set; }

        public string wChipBAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wStoreAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wStoreAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wStoreAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                //轉換
                //foreach (string currKey in wStoreChangeAmtDict.Keys) {
                //    if (!string.IsNullOrEmpty(rtnStr))
                //        rtnStr += "  ";
                //    rtnStr += "(";
                //    if (wStoreChangeAmtDict[currKey] > 0)
                //        rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreChangeAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + currCodeDisplay;
                //    else if (wStoreChangeAmtDict[currKey] < 0)
                //        rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreChangeAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + currCodeDisplay;
                //    rtnStr += ")";
                //}
                return rtnStr;
            }
            set { wChipBAmountStr = value; }
        }


        private Tuple<string, bool> GenerateAction() {
            string rtnStr = string.Empty;
            bool hasMore = wStoreAmtDict.Count > 1;
            bool isWithDrawal = false;
            foreach (string currKey in wStoreAmtDict.Keys) {
                if (wIsVoid == "Y") {
                    if (!string.IsNullOrEmpty(rtnStr)) {
                        rtnStr += "<wtxtCancel><wtxtActionWithdraw>";
                        isWithDrawal = true;
                    } else if (wStoreAmtDict[currKey] > 0) {
                        rtnStr += "<wtxtCancel><wtxtActionWithdraw>" + (hasMore ? currKey : string.Empty);
                        isWithDrawal = true;
                    } else if (wStoreAmtDict[currKey] < 0)
                        rtnStr += "<wtxtCancel><wtxtActionDeposit>" + (hasMore ? currKey : string.Empty);
                } else {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "<wtxtActionDeposit>";
                    else if (wStoreAmtDict[currKey] > 0)
                        rtnStr += "<wtxtActionDeposit>" + (hasMore ? currKey : string.Empty);
                    else if (wStoreAmtDict[currKey] < 0) {
                        rtnStr += "<wtxtActionWithdraw>" + (hasMore ? currKey : string.Empty);
                        isWithDrawal = true;
                    }
                }
            }
            //轉換
            return new Tuple<string, bool>(rtnStr, isWithDrawal);
        }
        private bool? _wIsWithdrawAction;

        public bool wIsWithdrawAction {
            get {
                if (_wIsWithdrawAction != null)
                    return _wIsWithdrawAction.Value;
                else {
                    var result = GenerateAction();
                    _wAction = result.Item1;
                    _wIsWithdrawAction = result.Item2;
                    return _wIsWithdrawAction.Value;
                }
            }

        }

        private string _wAction;

        public string wAction {
            get {
                if (_wAction != null)
                    return _wAction;
                else {
                    var result = GenerateAction();
                    _wAction = result.Item1;
                    _wIsWithdrawAction = result.Item2;
                    return _wAction;
                }
            }
            set { wAction = value; }
        }
        public string wChipIAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wChipIAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wChipIAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wChipIAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wChipIAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wChipIAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wChipIAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wChipIAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wChipIAmountStr = value; }
        }
        public string wCapitalFAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalFAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalFAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalFAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalFAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalFAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalFAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalFAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wCapitalFAmountStr = value; }
        }
        public string wCapitalMAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalMAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalMAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalMAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalMAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalMAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalMAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalMAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wCapitalMAmountStr = value; }
        }
        public string wCapitalHAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalHAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalHAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalHAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalHAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalHAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalHAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalHAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wCapitalHAmountStr = value; }
        }
        public string wCapitalCAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalCAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalCAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalCAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalCAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;

                    } else if (wCapitalCAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalCAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalCAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wCapitalCAmountStr = value; }
        }
        public string wCapitalSAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalSAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalSAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalSAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalSAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalSAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalSAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalSAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wCapitalSAmountStr = value; }
        }
        public string wCapitalOAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalOAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalOAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalOAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalOAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalOAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalOAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalOAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wCapitalOAmountStr = value; }
        }

        public string wCapitalGAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalGAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalGAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalGAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalGAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalGAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalGAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalGAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wCapitalGAmountStr = value; }
        }

        public string wIsVoid { get; set; }

        private bool __wIsVoidRemark { get; set; }

        public bool wIsVoidRemark {
            get {
                return __wIsVoidRemark;
            }
            set { __wIsVoidRemark = value; }
        }

        public string wRollBackChipBAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wStoreAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wStoreAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wStoreAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                //轉換
                foreach (string currKey in wStoreChangeAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    rtnStr += "(";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wStoreChangeAmtDict[currKey] > 0)
                        rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreChangeAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    else if (wStoreChangeAmtDict[currKey] < 0)
                        rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wStoreChangeAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    rtnStr += ")";
                }
                return rtnStr;
            }
            set { wRollBackChipBAmountStr = value; }
        }

        public string wRollBackChipIAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wChipIAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wChipIAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wChipIAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wChipIAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wChipIAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wChipIAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wChipIAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wRollBackChipIAmountStr = value; }
        }
        public string wRollBackCapitalFAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalFAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalFAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalFAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalFAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalFAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalFAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalFAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wRollBackCapitalFAmountStr = value; }
        }
        public string wRollBackCapitalMAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalMAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalMAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalMAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalMAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalMAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalMAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalMAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wRollBackCapitalMAmountStr = value; }
        }
        public string wRollBackCapitalHAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalHAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalHAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalHAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalHAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalHAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalHAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalHAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wRollBackCapitalHAmountStr = value; }
        }
        public string wRollBackCapitalCAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalCAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalCAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalCAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalCAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalCAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalCAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalCAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wRollBackCapitalCAmountStr = value; }
        }
        public string wRollBackCapitalSAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalSAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalSAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalSAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalSAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalSAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalSAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalSAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wRollBackCapitalSAmountStr = value; }
        }
        public string wRollBackCapitalOAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalOAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalOAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalOAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalOAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalOAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalOAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalOAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wRollBackCapitalOAmountStr = value; }
        }

        public string wRollBackCapitalGAmountStr {
            get {
                string rtnStr = string.Empty;
                string currCodeDisplay;
                foreach (string currKey in wCapitalGAmtDict.Keys) {
                    if (!string.IsNullOrEmpty(rtnStr))
                        rtnStr += "  ";
                    currCodeDisplay = currKey.ToSMSLvl3Tag();
                    if (wCapitalGAmtDict[currKey] > 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalGAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtWithdraw>";
                        else
                            rtnStr += "<wtxtWithdraw> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalGAmtDict[currKey]), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    } else if (wCapitalGAmtDict[currKey] < 0) {
                        if (_needReverseAction)
                            rtnStr += (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalGAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay + "<wtxtDeposit>";
                        else
                            rtnStr += "<wtxtDeposit> " + (Func.SMSFormatAmtWithBillionString(Func.GetValueByBase(wCapitalGAmtDict[currKey] * -1), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCodeDisplay;
                    }
                }
                return rtnStr;
            }
            set { wRollBackCapitalGAmountStr = value; }
        }

        public string wRollBackRemark {
            get {
                string rtnStr = "<wtxtSystemRollBack> [";
                if (!string.IsNullOrEmpty(wRollBackChipBAmountStr))
                    rtnStr += " <wtxtChipB>" + wRollBackChipBAmountStr;
                if (!string.IsNullOrEmpty(wRollBackChipIAmountStr))
                    rtnStr += " <wtxtChipI>" + wRollBackChipIAmountStr;
                if (!string.IsNullOrEmpty(wRollBackCapitalCAmountStr))
                    rtnStr += " <wtxtCapitalCType>" + wRollBackCapitalCAmountStr;
                if (!string.IsNullOrEmpty(wRollBackCapitalFAmountStr))
                    rtnStr += " <wtxtCapitalFType>" + wRollBackCapitalFAmountStr;
                if (!string.IsNullOrEmpty(wRollBackCapitalHAmountStr))
                    rtnStr += " <wtxtCapitalHType>" + wRollBackCapitalHAmountStr;
                if (!string.IsNullOrEmpty(wRollBackCapitalMAmountStr))
                    rtnStr += " <wtxtCapitalMType>" + wRollBackCapitalMAmountStr;
                if (!string.IsNullOrEmpty(wRollBackCapitalOAmountStr))
                    rtnStr += " <wtxtCapitalOType>" + wRollBackCapitalOAmountStr;
                if (!string.IsNullOrEmpty(wRollBackCapitalSAmountStr))
                    rtnStr += " <wtxtCapitalSType>" + wRollBackCapitalSAmountStr;
                if (!string.IsNullOrEmpty(wIOUTranStr)) {
                    wIsVoidRemark = true;
                    rtnStr += "\r\n" + wIOUTranStr;
                    wIsVoidRemark = false;
                }
                return rtnStr + "]";
            }
            set { wRollBackRemark = value; }
        }

        public List<SMSCentreIOUAmountModel> wIOULst { get; set; }

        public string wIOUTranStr {
            get {
                string _rtn = string.Empty;
                string _rtnIOU = string.Empty;
                string _rtnPenalty = string.Empty;
                int _rtnIOUCount = 0;
                int _rtnPenaltyCount = 0;
                decimal _iouAmount = decimal.Zero;
                string currCode = string.Empty;
                if (wIOULst != null) {
                    if (wIOULst.Any()) {
                        _rtnIOU += string.Empty;
                        string _strReturnType = string.Empty;
                        string _PreReturnType = string.Empty;
                        foreach (SMSCentreIOUAmountModel result in wIOULst) {
                            if (result.wTranType.EndsWith("R")) {
                                if (result.wType == string.Empty) {
                                    if (result.wReturnType == "M") _strReturnType = "<wtxtReturnType_M>";
                                    else if (result.wReturnType == "C") _strReturnType = "<wtxtReturnType_C>";
                                    else if (result.wReturnType == "R") _strReturnType = "<wtxtReturnType_R>";
                                    else if (result.wReturnType == "W") _strReturnType = "<wtxtReturnType_W>";
                                    else if (result.wReturnType == "S") _strReturnType = "<wtxtReturnType_S>";

                                    if (string.IsNullOrEmpty(_strReturnType)) _strReturnType = "<wtxtReturnType_M>";

                                } else if (result.wType == "F") {
                                    if (result.wReturnType == "M") _strReturnType = "<wtxtReturnType_M_Foreign>";
                                    else if (result.wReturnType == "C") _strReturnType = "<wtxtReturnType_C_Foreign>";
                                    else if (result.wReturnType == "R") _strReturnType = "<wtxtReturnType_R_Foreign>";
                                    else if (result.wReturnType == "W") _strReturnType = "<wtxtReturnType_W_Foreign>";
                                    else if (result.wReturnType == "S") _strReturnType = "<wtxtReturnType_S_Foreign>";

                                    if (string.IsNullOrEmpty(_strReturnType)) _strReturnType = "<wtxtReturnType_M_Foreign>";
                                } else {
                                    if (result.wReturnType == "M") _strReturnType = "<wtxtReturnType_M_Operation>";
                                    else if (result.wReturnType == "C") _strReturnType = "<wtxtReturnType_C_Operation>";
                                    else if (result.wReturnType == "R") _strReturnType = "<wtxtReturnType_R_Operation>";
                                    else if (result.wReturnType == "W") _strReturnType = "<wtxtReturnType_W_Operation>";
                                    else if (result.wReturnType == "S") _strReturnType = "<wtxtReturnType_S_Operation>";

                                    if (string.IsNullOrEmpty(_strReturnType)) _strReturnType = "<wtxtReturnType_M_Operation>";
                                }
                                if (_strReturnType != _PreReturnType && _PreReturnType != string.Empty) {
                                    _rtn += string.IsNullOrEmpty(_rtnIOU) ? string.Empty : ((string.IsNullOrEmpty(_rtn) ? string.Empty : "\r\n") + ((wIsVoid == "Y" && !wIsVoidRemark) ? "<wtxtCancel>" : string.Empty) + _PreReturnType);
                                    _rtn += string.IsNullOrEmpty(_rtnIOU) ? string.Empty : ("\r\n" + _rtnIOU);
                                    _rtn += (string.IsNullOrEmpty(_rtnPenalty) ? string.Empty : ((string.IsNullOrEmpty(_rtn) ? string.Empty : "\r\n") + ((wIsVoid == "Y" && !wIsVoidRemark) ? "<wtxtCancel>" : string.Empty) + "<wtxtRtnPanaltyAmt>" + "\r\n" + _rtnPenalty));
                                    _rtnIOU = string.Empty;
                                    _rtnPenalty = string.Empty;
                                    _PreReturnType = _strReturnType;
                                }
                                //<wtxtRtnPanaltyAmt>
                                if (result.wAmount > 0 || result.wAmount * -1 > 0) {
                                    _rtnIOU += (_rtnIOUCount > 0 ? "\r\n" : string.Empty) + result.wCurrCodeDisplay + "：" + (Func.SMSFormatAmtWithBillionString(Math.Abs(Func.GetValueByBase(result.wAmount)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y'));
                                    _rtnIOUCount++;
                                }
                                if (result.wPenaltyRtnAmount > 0 || result.wPenaltyRtnAmount * -1 > 0) {
                                    _rtnPenalty += (_rtnPenaltyCount > 0 ? "\r\n" : string.Empty) + (result.wCurrCodeDisplay + "：" + (Func.SMSFormatAmtWithBillionString(Math.Abs(Func.GetValueByBase(result.wPenaltyRtnAmount)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')));
                                    _rtnPenaltyCount++;
                                }
                            } else {
                                _iouAmount += result.wAmount ?? decimal.Zero;
                                currCode = result.wCurrCodeDisplay;
                            }
                        }
                        _rtn += string.IsNullOrEmpty(_rtnIOU) ? string.Empty : ((string.IsNullOrEmpty(_rtn) ? string.Empty : "\r\n") + ((wIsVoid == "Y" && !wIsVoidRemark) ? "<wtxtCancel>" : string.Empty) + _strReturnType);
                        _rtn += string.IsNullOrEmpty(_rtnIOU) ? string.Empty : ("\r\n" + _rtnIOU);
                        _rtn += (string.IsNullOrEmpty(_rtnPenalty) ? string.Empty : ((string.IsNullOrEmpty(_rtn) ? string.Empty : "\r\n") + ((wIsVoid == "Y" && !wIsVoidRemark) ? "<wtxtCancel>" : string.Empty) + "<wtxtRtnPanaltyAmt>" + "\r\n" + _rtnPenalty));
                        if (_iouAmount != decimal.Zero) {
                            _rtn += ((wIsVoid == "Y" && !wIsVoidRemark) ? "<wtxtCancel>" : string.Empty) + "<wtxtWithdrawM>：" + (Func.SMSFormatAmtWithBillionString(Math.Abs(Func.GetValueByBase(_iouAmount)), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y')) + " " + currCode;
                        }
                    }
                }
                return _rtn;
            }
            set { wIOUTranStr = value; }
        }

        public string wMthInterestAmtStr { get; set; }

        private string _wtagCapitalMGrpTtlDtl;
        public string wtagCapitalMGrpTtlDtl {
            get {
                string _rtn = string.Empty;
                List<Share.Models.MultiCurrAmtModel> _multiStoreAmountLst = new List<Share.Models.MultiCurrAmtModel>();
                if (!string.IsNullOrEmpty(wMthInterestAmtStr)) {
                    string[] _multiCurrAmt = wMthInterestAmtStr.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                    for (int i = 0; i < _multiCurrAmt.Length; i++) {
                        MultiCurrAmtModel _multiStoretotalAmount = new MultiCurrAmtModel();
                        string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                        _multiStoretotalAmount.wCurrCode = _multiCurrAmtLst[0];
                        _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                        if (_multiStoretotalAmount.wAmount != 0) {
                            _multiStoreAmountLst.Add(_multiStoretotalAmount);
                        }
                    }
                    if (_multiStoreAmountLst.Any()) {
                        foreach (var _multiStoretotalAmt in _multiStoreAmountLst.OrderBy(o => o.wSeq)) {
                            //_rtn = "<wtxt" + _multiStoretotalAmt.wCurrCode + ">" + Func.FormatAmtWithBillionString(Func.GetValueByBase(_multiStoretotalAmt.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                            _rtn += (string.IsNullOrEmpty(_rtn) ? string.Empty : "\r\n") + _multiStoretotalAmt.wCurrCode.ToSMSLvl3Tag() + ":" + Func.FormatAmtWithBillionString(Func.GetValueByBase(_multiStoretotalAmt.wAmount), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                        }
                    }
                }
                return _rtn;
            }
            set { _wtagCapitalMGrpTtlDtl = value; }
        }

        public string wRatioStr { get; set; }
    }
}