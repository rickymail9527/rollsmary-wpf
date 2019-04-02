using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Models.SMS {

    /// <summary>
    /// 轉碼-轉碼按場日結 - 戶主
    /// </summary>
    public class SMSRollDailyModel {
        public string wAgentCode { get; set; }
        public DateTime wCreateDate { get; set; }
        public decimal wMthlyTotal { get; set; }

        public string wMthlyTotalStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wMthlyTotal), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
        }

        public decimal wDailyTotal { get; set; }

        public string wDailyTotalStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wDailyTotal), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
        }

        public string wWrittenLang { get; set; }
        public List<CompanyRollingModel> wRolling { get; set; }
        public List<Option> wLangDescList { get; set; }

        public string wClientCompRolling {
            get {
                string _rtn = "";
                if (wRolling == null) {
                    return _rtn;
                }
                string _displayCurrCode = "";
                if (wLangDescList == null) {
                    wLangDescList = CurrCodeLst.Options;
                }
                foreach (CompanyRollingModel _cstr in wRolling) {
                    _displayCurrCode = string.Format("<wtxt{0}>", _cstr.wCurrCode);
                    if (_cstr.wCurrCode != "") {
                        _rtn += "\r\n" + _cstr.wCompCName + ": " + Func.FormatAmtWithBillionString(Func.GetValueByBase(_cstr.wCompRolling), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + _displayCurrCode;
                    }
                }

                return _rtn;
            }
        }

        public string wClientCurrRolling {
            get {
                string _rtn = "";
                if (wRolling == null) {
                    return _rtn;
                }
                string _displayCurrCode = "";
                List<CompanyRollingModel> _grplst = wRolling.GroupBy(p => new { p.wCurrCode }).OrderBy(p => p.Key.wCurrCode).Select(p => p.First()).ToList();
                foreach (CompanyRollingModel _cstr in _grplst.Where(q => q.wCurrCode != "")) {
                    _displayCurrCode = string.Format("<wtxt{0}>", _cstr.wCurrCode);
                    _rtn += "\r\n" + "<wtxtWholeDay>" + _displayCurrCode + "<wtxtTotalRoll>" + ":" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wRolling.Where(q => q.wCurrCode == _cstr.wCurrCode).Sum(q => q.wCompRolling)), "HKG", ConstantString.STR_AMT_FORMAT, 'Y');
                }
                return _rtn;
            }
        }
    }
}