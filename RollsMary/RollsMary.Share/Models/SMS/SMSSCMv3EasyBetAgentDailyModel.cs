using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Models.SMS {
    public class SMSSCMv3EasyBetAgentDailyModel {
        public string wAgentCodeIn { get; set; }
        public int wTotCustBetCnt { get; set; }
        public int wTotCustFundInCnt { get; set; }
        public string wWrittenLang { get; set; }
        public DateTime wDate { get; set; }
        public string wTotFundInAmt { get; set; }
        public string wTotFundOutAmt { get; set; }
        public string wEasyBetTotAmt { get; set; }
        public string wAgentCode_Display { get; set; }
        public string wAgentCName { get; set; }
        public string wAgentNickName { get; set; }
        public string wMDBossCName { get; set; }
        public string wMDBossNickName { get; set; }
        public List<SMSSCMv3EasyBetAgentDaily_CustModel> wCustLst { get; set; }
        public List<SMSSCMv3EasyBetAgentDaily_CustModel> wDistinctCustLst {
            get {
                if (wCustLst == null)
                    return new List<SMSSCMv3EasyBetAgentDaily_CustModel>();

                //Group by CustomerID
                List<SMSSCMv3EasyBetAgentDaily_CustModel> _tmp = new List<SMSSCMv3EasyBetAgentDaily_CustModel>();

                foreach (SMSSCMv3EasyBetAgentDaily_CustModel c in wCustLst) {
                    if (_tmp.Any(l => l.wTelbCustomerID == c.wTelbCustomerID)) {
                        var _cust = wCustLst.Where(l => l.wTelbCustomerID == c.wTelbCustomerID).FirstOrDefault();
                        _cust.wTotWinLoss_Date_Str += Environment.NewLine + ((c.wTotWinLoss_Date > 0) ? "上" : ((c.wTotWinLoss_Date < 0) ? "下" : "")) + (Func.FormatAmtWithBillionString(Func.GetValueByBase(c.wTotWinLoss_Date), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + c.wCurrCode);
                        _cust.wTotWinLoss_Mth_Str += Environment.NewLine + ((c.wTotWinLoss_Mth > 0) ? "上" : ((c.wTotWinLoss_Mth < 0) ? "下" : "")) + (Func.FormatAmtWithBillionString(Func.GetValueByBase(c.wTotWinLoss_Mth), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + c.wCurrCode);
                        _cust.wTotRolling_Date_Str += Environment.NewLine + (Func.FormatAmtWithBillionString(Func.GetValueByBase(c.wTotRolling_Date), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + c.wCurrCode);
                        _cust.wTotRolling_Mth_Str += Environment.NewLine + (Func.FormatAmtWithBillionString(Func.GetValueByBase(c.wTotRolling_Mth), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + c.wCurrCode);
                        _cust.wTotTableCheckOutAmt_Str += " " + (Func.FormatAmtWithBillionString(Func.GetValueByBase(c.wTotTableCheckOutAmt), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "")) + c.wCurrCode;
                    } else {
                        _tmp.Add(new SMSSCMv3EasyBetAgentDaily_CustModel {
                            wAgentCodeIn = c.wAgentCodeIn,
                            wCurrCode = c.wCurrCode,
                            wCustCName = c.wCustCName,
                            wCustomerRid = c.wCustomerRid,
                            wTelbCustomerID = c.wTelbCustomerID,
                            wStatus = c.wStatus,
                            wTotWinLoss_Date_Str = Environment.NewLine + ((c.wTotWinLoss_Date > 0) ? "上" : ((c.wTotWinLoss_Date < 0) ? "下" : "")) + (Func.FormatAmtWithBillionString(Func.GetValueByBase(c.wTotWinLoss_Date), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + c.wCurrCode),
                            wTotWinLoss_Mth_Str = Environment.NewLine + ((c.wTotWinLoss_Mth > 0) ? "上" : ((c.wTotWinLoss_Mth < 0) ? "下" : "")) + (Func.FormatAmtWithBillionString(Func.GetValueByBase(c.wTotWinLoss_Mth), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + c.wCurrCode),
                            wTotRolling_Date_Str = Environment.NewLine + (Func.FormatAmtWithBillionString(Func.GetValueByBase(c.wTotRolling_Date), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + c.wCurrCode),
                            wTotRolling_Mth_Str = Environment.NewLine + (Func.FormatAmtWithBillionString(Func.GetValueByBase(c.wTotRolling_Mth), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + c.wCurrCode),
                            wTotTableCheckOutAmt_Str = c.wTelbCustomerID + " " + c.wCustCName + "：" + (Func.FormatAmtWithBillionString(Func.GetValueByBase(c.wTotTableCheckOutAmt), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "")) + c.wCurrCode
                        });
                    }
                }

                return _tmp;
            }
            set { wDistinctCustLst = value; }
        }

        public string wCustDetailStr {
            get {
                string _rtn = "";

                if (wDistinctCustLst.Count == 0)
                    return _rtn;

                foreach (var _cust in wDistinctCustLst) {
                    _rtn = _rtn + Environment.NewLine + "客人：" + _cust.wTelbCustomerID + " " + _cust.wCustCName + Environment.NewLine +
                    "本日上下數： " + _cust.wTotWinLoss_Date_Str + Environment.NewLine +
                    "本月上下數： " + _cust.wTotWinLoss_Mth_Str + Environment.NewLine +
                    "本日轉碼數： " + _cust.wTotRolling_Date_Str + Environment.NewLine +
                    "本月轉碼數： " + _cust.wTotRolling_Mth_Str + Environment.NewLine;
                }

                return _rtn;
            }
            set { wCustDetailStr = value; }
        }

        public string wTotFundInAmt_Date_Str {
            get {
                string _rtn = "";

                if (string.IsNullOrEmpty(wTotFundInAmt))
                    return _rtn;

                List<string> _fundinlst = wTotFundInAmt.Split('|').ToList();

                foreach (var _fundin in _fundinlst) {
                    _rtn = _rtn + _fundin.Split(':')[1] + " " + ((wWrittenLang == "ENG") ? " " + "<wtxtMil>" : "<wtxtTenK>") + " " + _fundin.Split(':')[0];
                }

                return _rtn;
            }
            set { wTotFundInAmt_Date_Str = value; }
        }
        public string wTotFundOutAmt_Date_Str {
            get {
                string _rtn = "";

                if (string.IsNullOrEmpty(wTotFundOutAmt))
                    return _rtn;

                List<string> _fundoutlst = wTotFundOutAmt.Split('|').ToList();

                foreach (var _fundout in _fundoutlst) {
                    _rtn = _rtn + _fundout.Split(':')[1] + " " + ((wWrittenLang == "ENG") ? " " + "<wtxtMil>" : "<wtxtTenK>") + " " + _fundout.Split(':')[0];
                }

                return _rtn;
            }
            set { wTotFundOutAmt_Date_Str = value; }
        }
        public string wEasyBetTotAmt_Str {
            get {
                string _rtn = "";

                if (string.IsNullOrEmpty(wEasyBetTotAmt))
                    return _rtn;

                List<string> _bettotlst = wEasyBetTotAmt.Split('|').ToList();

                foreach (var _totamtlist in _bettotlst) {
                    _rtn = _rtn + _totamtlist.Split(':')[1] + " " + ((wWrittenLang == "ENG") ? " " + "<wtxtMil>" : "<wtxtTenK>") + " " + _totamtlist.Split(':')[0];
                }

                return _rtn;
            }
            set { wTotFundOutAmt_Date_Str = value; }
        }
        public string wEasyBetTotAmtDtl {
            get {
                string _rtn = "";

                if (wDistinctCustLst.Count == 0)
                    return _rtn;

                foreach (var _cust in wDistinctCustLst) {
                    _rtn = _rtn + _cust.wTotTableCheckOutAmt_Str + Environment.NewLine;
                }

                return _rtn;
            }
            set { wCustDetailStr = value; }
        }

        public string wMDBossCNameStr {
            get {
                string _rtn = "";

                if (string.IsNullOrEmpty(wMDBossCName))
                    return _rtn;

                _rtn = Environment.NewLine + "幕老： " + wMDBossCName;

                return _rtn;
            }
            set { wMDBossCNameStr = value; }
        }

        public string wMDBossNickNameStr {
            get {
                string _rtn = "";

                if (string.IsNullOrEmpty(wMDBossNickName))
                    return _rtn;

                _rtn = Environment.NewLine + "幕老暱稱： " + wMDBossNickName;

                return _rtn;
            }
            set { wMDBossNickNameStr = value; }
        }

        public string wAgentNickNameStr {
            get {
                string _rtn = "";

                if (string.IsNullOrEmpty(wAgentNickName))
                    return _rtn;

                _rtn = Environment.NewLine + "戶主暱稱： " + wAgentNickName;

                return _rtn;
            }
            set { wAgentNickNameStr = value; }
        }
    }
}
