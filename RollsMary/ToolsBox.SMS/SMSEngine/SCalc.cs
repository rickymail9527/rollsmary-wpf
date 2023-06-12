using SMSEngine.Models;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Threading;

namespace SMSEngine {

    public static partial class SCalc {

        public static dynamic TestAdder1(dynamic p1, dynamic p2) {
            return p1 + p2;
        }

        public static string GetTS(string p1, string p2, List<SMSStage3Model> pl3List) {
            var resultString = "";
            var result1 = pl3List.Where(r => r.wTemplateName == p1 && r.wLang == p2).FirstOrDefault();
            if (result1 == null)
                resultString = "!Missing L3 DBTemplate <" + p1 + ">" + p2 + "!";
            else
                resultString = result1.wValue;
            return resultString;
        }

        public static decimal CapitalCalc(decimal p_Capital, decimal pCapital_FxRate, decimal pCust_FxRate,
decimal pCapital_FxRateDiv, decimal pCust_FxRateDiv, decimal pCustFx_RateDiv, bool pDoGetValueByBase) {
            decimal result = Math.Round(p_Capital * ((pCapital_FxRate == 0) ? 1 : pCapital_FxRate) *
            ((pCust_FxRate == 0) ? 1 : pCust_FxRate) /
            ((pCapital_FxRateDiv == 0) ? 1 : pCapital_FxRateDiv) /
            ((pCust_FxRateDiv == 0) ? 1 : pCustFx_RateDiv), 0);
            if (pDoGetValueByBase)
                GetValueByBase(result);
            return result;
        }

        public static string CurrencyAmtToListStr(string pStr) {
            string __rtn = "";

            return __rtn;
        }

        //public static double GetValueByBase(double? pValue, int pBase = 10000)
        //{
        //    double _result = (pValue ?? 0) / pBase;
        //    return _result;
        //}
        public static dynamic GetValueByBase(dynamic pValue, int pBase = 10000) {
            dynamic _result = (pValue ?? 0) / pBase;
            return _result;
        }

        public static bool DoAction(Action a) {
            a();
            return true;
        }

        public static bool SetExpando(dynamic pVar, string pVarName, dynamic pValue) {
            ((IDictionary<String, Object>)pVar)[pVarName] = pValue;
            return true;
        }

        public static dynamic GetExpando(dynamic pVar, string pVarName) {
            var a = ((IDictionary<String, Object>)pVar)[pVarName];
            var vt = a.GetType();
            dynamic d = ConvertD(a, vt);
            return d;
        }

        public static bool SetDict(dynamic pVar, string pVarName, dynamic pValue) {
            ((IDictionary<string, dynamic>)pVar)[pVarName] = pValue;
            return true;
        }

        public static dynamic GetDict(dynamic pVar, string pVarName) {
            var a = ((IDictionary<string, dynamic>)pVar)[pVarName];
            var vt = a.GetType();
            dynamic d = ConvertD(a, vt);
            return d;
        }

        public static dynamic ConvertD(dynamic source, Type dest) {
            return Convert.ChangeType(source, dest);
        }

        public static int AsInt(object a) {
            return (int)(a ?? (int)0);
        }

        public static decimal AsDecimal(object a) {
            return (decimal)(a ?? (decimal)0);
        }

        public static DateTime AsDateTime(object a) {
            return (DateTime)(a ?? DateTime.Now);
        }

        public static string CurrencyAmtToAmtCurrencyStr(string pCash, decimal pCashChipHKD, string pLangCode) {

            List<MultiCurrAmt> _multiStoreAmountLst = new List<MultiCurrAmt>();
            string _msgStoretttl = "";
            string[] _multiCurrAmt = pCash.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            for (int i = 0; i < _multiCurrAmt.Length; i++) {
                MultiCurrAmt _multiStoretotalAmount = new MultiCurrAmt();
                string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                _multiStoretotalAmount.wCurrCode = _multiCurrAmtLst[0];
                _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                _multiStoreAmountLst.Add(_multiStoretotalAmount);
            }
            if (_multiStoreAmountLst.Any()) {
                foreach (var _multiStoretotalAmt in _multiStoreAmountLst.OrderBy(o => o.wSeq)) {
                    if (_multiStoretotalAmt.wCurrCode == "TWD")
                        continue;
                    if (pLangCode == "zh-TW") {
                        _msgStoretttl += string.Format("{0} {1}", formatHKGAmtWithString(_multiStoretotalAmt.wAmount), _multiStoretotalAmt.wCurrCode.ToSMSLvl3Tag());
                    } else {
                        _msgStoretttl += string.Format("{0} {1}", formatAmtWithString(_multiStoretotalAmt.wAmount), _multiStoretotalAmt.wCurrCode.ToSMSLvl3Tag());
                    }
                }
            }
            return _msgStoretttl;
        }

        public static string CurrencyAmtToListStr(string pCash, decimal pCashChipHKD, string pLangCode) {

            List<MultiCurrAmt> _multiStoreAmountLst = new List<MultiCurrAmt>();
            string _msgStoretttl = "";
            string[] _multiCurrAmt = pCash.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            for (int i = 0; i < _multiCurrAmt.Length; i++) {
                MultiCurrAmt _multiStoretotalAmount = new MultiCurrAmt();
                string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                _multiStoretotalAmount.wCurrCode = _multiCurrAmtLst[0];
                _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                //if (_multiStoretotalAmount.wAmount != 0) {
                _multiStoreAmountLst.Add(_multiStoretotalAmount);
                //}
            }
            if (_multiStoreAmountLst.Any()) {


                foreach (var _multiStoretotalAmt in _multiStoreAmountLst.OrderBy(o => o.wSeq)) {
                    if (_multiStoretotalAmt.wCurrCode == "TWD")
                        continue;

                    _msgStoretttl += Environment.NewLine;
                    //_msgStoretttl += "<wtxt" + _multiStoretotalAmt.wCurrCode + ">: ";
                    _msgStoretttl += _multiStoretotalAmt.wCurrCode.ToSMSLvl3Tag() + "：";
                    if (pLangCode == "zh-TW") {
                        _msgStoretttl += formatHKGAmtWithString(_multiStoretotalAmt.wAmount);
                    } else {
                        _msgStoretttl += formatAmtWithString(_multiStoretotalAmt.wAmount);
                    }

                }

                //if (pCashChipHKD != 0) {
                //    _msgStoretttl += Environment.NewLine;

                //    if (pLangCode == "zh-TW") {
                //        _msgStoretttl += "<wtxtGlobalTtl>: " + formatHKGAmtWithString(pCashChipHKD);
                //    }
                //    else {
                //        _msgStoretttl += "<wtxtGlobalTtl>: " + formatAmtWithString(pCashChipHKD);
                //    }

                //}
            }
            return _msgStoretttl;
        }

        public static string TypeAmtToListStrLocal(string pCash, string pLangCode) {

            List<MultiAmt> _multiStoreAmountLst = new List<MultiAmt>();
            string _msgStoretttl = "";
            string[] _multiAmt = pCash.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            for (int i = 0; i < _multiAmt.Length; i++) {
                MultiAmt _multiStoretotalAmount = new MultiAmt();
                string[] _multiCurrAmtLst = _multiAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                _multiStoretotalAmount.wType = _multiCurrAmtLst[0];
                _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                _multiStoreAmountLst.Add(_multiStoretotalAmount);
            }
            if (_multiStoreAmountLst.Any()) {
                foreach (var _multiStoretotalAmt in _multiStoreAmountLst.OrderBy(o => o.wSeq)) {
                    _msgStoretttl += Environment.NewLine;
                    _msgStoretttl += _multiStoretotalAmt.wType.ToSMSLvl3Tag() + "：";
                    if (pLangCode == "zh-TW") {
                        _msgStoretttl += formatHKGAmtWithString(_multiStoretotalAmt.wAmount);
                    } else {
                        _msgStoretttl += formatAmtWithString(_multiStoretotalAmt.wAmount);
                    }

                }

            }
            return _msgStoretttl;
        }

        public static string IOUCurrencyAmtToListStr(string pCash, decimal pCashChipHKD, string pLangCode) {

            List<MultiCurrAmt> _multiStoreAmountLst = new List<MultiCurrAmt>();
            string _msgStoretttl = "";
            string[] _multiCurrAmt = pCash.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            for (int i = 0; i < _multiCurrAmt.Length; i++) {
                MultiCurrAmt _multiStoretotalAmount = new MultiCurrAmt();
                string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                _multiStoretotalAmount.wCurrCode = _multiCurrAmtLst[0];
                _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                //if (_multiStoretotalAmount.wAmount != 0) {
                _multiStoreAmountLst.Add(_multiStoretotalAmount);
                //}
            }
            if (_multiStoreAmountLst.Any()) {
                foreach (var _multiStoretotalAmt in _multiStoreAmountLst.OrderBy(o => o.wSeq)) {
                    _msgStoretttl += "<wtxtUpLvTotalM>：";
                    if (pLangCode == "zh-TW") {
                        _msgStoretttl += formatHKGAmtWithString(_multiStoretotalAmt.wAmount);
                    } else {
                        _msgStoretttl += formatAmtWithString(_multiStoretotalAmt.wAmount);
                    }
                    _msgStoretttl += " " + _multiStoretotalAmt.wCurrCode.ToSMSLvl3Tag() + Environment.NewLine;
                }
            }
            return _msgStoretttl;
        }

        public static string IOUUpLevelCurrencyAmtToListStr(string pCash, decimal pCashChipHKD, string pLangCode) {

            List<MultiCurrAmt> _multiStoreAmountLst = new List<MultiCurrAmt>();
            string _msgStoretttl = "";
            string[] _multiCurrAmt = pCash.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            for (int i = 0; i < _multiCurrAmt.Length; i++) {
                MultiCurrAmt _multiStoretotalAmount = new MultiCurrAmt();
                string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                _multiStoretotalAmount.wCurrCode = _multiCurrAmtLst[0];
                _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                //if (_multiStoretotalAmount.wAmount != 0) {
                _multiStoreAmountLst.Add(_multiStoretotalAmount);
                //}
            }
            if (_multiStoreAmountLst.Any()) {
                foreach (var _multiStoretotalAmt in _multiStoreAmountLst.OrderBy(o => o.wSeq)) {
                    _msgStoretttl += "<wtxtUpLvLineTotalM><wtxtWithDownLv>：";
                    if (pLangCode == "zh-TW") {
                        _msgStoretttl += formatHKGAmtWithString(_multiStoretotalAmt.wAmount);
                    } else {
                        _msgStoretttl += formatAmtWithString(_multiStoretotalAmt.wAmount);
                    }
                    _msgStoretttl += " " + _multiStoretotalAmt.wCurrCode.ToSMSLvl3Tag() + Environment.NewLine;
                }
            }
            return _msgStoretttl;
        }

        public static string IOUUpLevelCurrencyAmtToListStrNew(string pCash, decimal pCashChipHKD, string pLangCode) {

            List<MultiCurrAmt> _multiStoreAmountLst = new List<MultiCurrAmt>();
            string _msgStoretttl = "";
            string[] _multiCurrAmt = pCash.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            for (int i = 0; i < _multiCurrAmt.Length; i++) {
                string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                if (_multiCurrAmtLst[0].Equals("TWD"))
                    continue;
                MultiCurrAmt _multiStoretotalAmount = new MultiCurrAmt();
                _multiStoretotalAmount.wCurrCode = _multiCurrAmtLst[0];
                _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                //if (_multiStoretotalAmount.wAmount != 0) {
                _multiStoreAmountLst.Add(_multiStoretotalAmount);
                //}
            }
            if (_multiStoreAmountLst.Any()) {
                foreach (var _multiStoretotalAmt in _multiStoreAmountLst.OrderBy(o => o.wSeq)) {
                    //if (_multiStoretotalAmt.wCurrCode != "USD") {
                    _msgStoretttl += _multiStoretotalAmt.wCurrCode.ToSMSLvl3Tag() + "：";
                    // 2023-06-09 Osborn fix OP#562
                    switch (pLangCode) {
                        case "zh-TW":
                        case "HKG":
                        case "CHN":
                            _msgStoretttl += formatHKGAmtWithString(_multiStoretotalAmt.wAmount);
                            break;
                        default:
                            _msgStoretttl += formatAmtWithString(_multiStoretotalAmt.wAmount);
                            break;
                    }
                    /*
                    if (pLangCode == "zh-TW") {
                        _msgStoretttl += formatHKGAmtWithString(_multiStoretotalAmt.wAmount);
                    } else {
                        _msgStoretttl += formatAmtWithString(_multiStoretotalAmt.wAmount);
                    }*/
                    _msgStoretttl += Environment.NewLine;
                    //}
                }
            }
            return _msgStoretttl;
        }

        public static string formatAmtWithString(decimal pAmount) {
            if (pAmount >= 1000000000) {
                return (pAmount / 1000000000).ToString("#,##0.#########") + "<wtxtBillion>";
            } else {
                return (pAmount / 1000000).ToString("#,##0.######") + "<wtxtMil>";
            }
        }

        public static string formatHKGAmtWithString(decimal pAmount) {
            if (pAmount >= 100000000) {
                return (pAmount / 100000000).ToString("#,##0.########") + "<wtxtOneHundM>";
            } else {
                return (pAmount / 10000).ToString("#,##0.####") + "<wtxtTenK>";
            }
        }

        public static string ConvertIOUReturnLst(string pIOURtnStr) {
            string wtxtRefNo = "";
            List<MultiIOURtn> _multiRtnAmountLst = new List<MultiIOURtn>();
            string[] _multiCurrAmt = pIOURtnStr.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            for (int i = 0; i < _multiCurrAmt.Length; i++) {
                MultiIOURtn _multiRtnAmount = new MultiIOURtn();
                string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                _multiRtnAmount.wRefNo = _multiCurrAmtLst[0];
                _multiRtnAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                _multiRtnAmount.wPenaltyAmount = Convert.ToDecimal(_multiCurrAmtLst[2]);
                //if (_multiStoretotalAmount.wAmount != 0) {
                _multiRtnAmountLst.Add(_multiRtnAmount);
                //}
            }
            if (_multiRtnAmountLst.Any()) {
                foreach (MultiIOURtn _multiStoretotalAmt in _multiRtnAmountLst) {

                    wtxtRefNo += Environment.NewLine;
                    wtxtRefNo += "- <wtxtRefNo>" + _multiStoretotalAmt.wRefNo + "：+" + formatAmtWithString(_multiStoretotalAmt.wAmount);
                    if (_multiStoretotalAmt.wPenaltyAmount != 0) {
                        wtxtRefNo += " <wtxtRtnPanaltyAmt>：" + formatAmtWithString(_multiStoretotalAmt.wPenaltyAmount);
                    }

                }

                if (_multiRtnAmountLst.Sum(q => q.wAmount) > 0) {
                    wtxtRefNo += Environment.NewLine;
                    wtxtRefNo += "<txtwTtlIOUOutAmt>：" + formatAmtWithString(_multiRtnAmountLst.Sum(q => q.wAmount));
                }

                if (_multiRtnAmountLst.Sum(q => q.wPenaltyAmount) != 0) {
                    wtxtRefNo += " <wtxtTtlIOUPenaltyRtnAmt>：" + formatAmtWithString(_multiRtnAmountLst.Sum(q => q.wPenaltyAmount));
                }

            }

            return wtxtRefNo;
        }

        public static string ConvertIOUReturnLstHKG(string pIOURtnStr) {
            string wtxtRefNo = "";
            List<MultiIOURtn> _multiRtnAmountLst = new List<MultiIOURtn>();
            string _msgStoretttl = "";
            string[] _multiCurrAmt = pIOURtnStr.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            for (int i = 0; i < _multiCurrAmt.Length; i++) {
                MultiIOURtn _multiRtnAmount = new MultiIOURtn();
                string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                _multiRtnAmount.wRefNo = _multiCurrAmtLst[0];
                _multiRtnAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                _multiRtnAmount.wPenaltyAmount = Convert.ToDecimal(_multiCurrAmtLst[2]);
                //if (_multiStoretotalAmount.wAmount != 0) {
                _multiRtnAmountLst.Add(_multiRtnAmount);
                //}
            }
            if (_multiRtnAmountLst.Any()) {


                foreach (MultiIOURtn _multiStoretotalAmt in _multiRtnAmountLst) {

                    wtxtRefNo += Environment.NewLine;
                    wtxtRefNo += "- <wtxtRefNo>" + _multiStoretotalAmt.wRefNo + "：+" + formatHKGAmtWithString(_multiStoretotalAmt.wAmount);
                    if (_multiStoretotalAmt.wPenaltyAmount != 0) {
                        wtxtRefNo += " <wtxtRtnPanaltyAmt>：" + formatHKGAmtWithString(_multiStoretotalAmt.wPenaltyAmount);
                    }

                }
                wtxtRefNo += Environment.NewLine;
                wtxtRefNo += "<wtxtTtlIOUOutAmt>：" + formatHKGAmtWithString(_multiRtnAmountLst.Sum(q => q.wAmount));
                if (_multiRtnAmountLst.Sum(q => q.wPenaltyAmount) != 0) {
                    wtxtRefNo += " <wtxtTtlIOUPenaltyRtnAmt>：" + formatHKGAmtWithString(_multiRtnAmountLst.Sum(q => q.wPenaltyAmount));
                }


            }

            return wtxtRefNo;
        }

        public static string CurruncyToLangStr(string pCurrCode) {
            return "<wtxt" + pCurrCode + ">";
        }


        public static string ConvertUsrID(string pUsrID, string pUsrCName) {
            return (pUsrID + " " + pUsrCName).Trim();
        }

        public static string ConvertDateFormat(DateTime pDateTime, string pFormat, string pisUCTCode) {
            string _utcCode = "";
            if (pisUCTCode == "Y") {
                _utcCode = " " + DateTime.Now.ToString("\"UTC\"z");
            }

            return pDateTime.ToString(pFormat) + _utcCode;
        }

        public static string ConvertIOUReturnType(string pType, string pReturnType) {
            string _strReturnType = "";

            if (pType == "") {

                if (pReturnType == "M") _strReturnType = "<wtxtReturnType_M>";
                else if (pReturnType == "C") _strReturnType = "<wtxtReturnType_C>";
                else if (pReturnType == "R") _strReturnType = "<wtxtReturnType_R>";
                else if (pReturnType == "W") _strReturnType = "<wtxtReturnType_W>";
                else if (pReturnType == "S") _strReturnType = "<wtxtReturnType_S>";

                if (string.IsNullOrEmpty(_strReturnType)) _strReturnType = "<wtxtReturnType_M>";

            } else if (pType == "F") {
                if (pReturnType == "M") _strReturnType = "<wtxtReturnType_M_Foreign>";
                else if (pReturnType == "C") _strReturnType = "<wtxtReturnType_C_Foreign>";
                else if (pReturnType == "R") _strReturnType = "<wtxtReturnType_R_Foreign>";
                else if (pReturnType == "W") _strReturnType = "<wtxtReturnType_W_Foreign>";
                else if (pReturnType == "S") _strReturnType = "<wtxtReturnType_S_Foreign>";

                if (string.IsNullOrEmpty(_strReturnType)) _strReturnType = "<wtxtReturnType_M_Foreign>";
            } else {
                if (pReturnType == "M") _strReturnType = "<wtxtReturnType_M_Operation>";
                else if (pReturnType == "C") _strReturnType = "<wtxtReturnType_C_Operation>";
                else if (pReturnType == "R") _strReturnType = "<wtxtReturnType_R_Operation>";
                else if (pReturnType == "W") _strReturnType = "<wtxtReturnType_W_Operation>";
                else if (pReturnType == "S") _strReturnType = "<wtxtReturnType_S_Operation>";

                if (string.IsNullOrEmpty(_strReturnType)) _strReturnType = "<wtxtReturnType_M_Operation>";
            }

            return _strReturnType;
        }



        public static DateTime DateTimeToLocal(object value, Type targetType, object parameter, CultureInfo culture) {
            if (((DateTime)value) == DateTime.MinValue) return DateTime.MinValue;

            DateTime _utcData = ((DateTime)value).AddHours(-8);
            DateTime _utcDateTime = new DateTime(_utcData.Year, _utcData.Month, _utcData.Day, _utcData.Hour, _utcData.Minute, _utcData.Second, _utcData.Millisecond, DateTimeKind.Utc);
            return TimeZoneInfo.ConvertTime(_utcDateTime, TimeZoneInfo.Local);
        }

        public static object DateTimeConvert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            DateTime? bindingDate = value as DateTime?;

            if (culture == null) {
                culture = Thread.CurrentThread.CurrentUICulture;
            }

            if (bindingDate != null) {
                string dateTimeFormat = parameter as string;
                return bindingDate.Value.ToString(dateTimeFormat, culture);
            }

            return string.Empty;
        }



        public static bool AsBool(object a) {
            return (bool)a;
        }



        public static string ToSMSLvl3Tag(this string str, string format = "<wtxt{0}>") {
            return string.Format(format, str);
        }


        public class MultiCurrAmt {
            public string wCurrCode { get; set; }
            public decimal wAmount { get; set; }

            public int wSeq {
                get {
                    if (wCurrCode == "VND")
                        wCurrCode = "DONG";

                    return (int)Enum.Parse(typeof(Currency), wCurrCode);
                }
            }
        }

        public class MultiAmt {
            public string wType { get; set; }
            public decimal wAmount { get; set; }
            public int wSeq {
                get {
                    switch (wType) {
                        case "ALLSTORE":
                            return 1;
                        case "STORE_C":
                            return 2;
                        case "STORE_CC":
                            return 3;
                        default:
                            return 4;
                    }
                }
            }
        }

        public class MultiIOURtn {
            public string wRefNo { get; set; }
            public decimal wAmount { get; set; }
            public decimal wPenaltyAmount { get; set; }
        }


    }


}
