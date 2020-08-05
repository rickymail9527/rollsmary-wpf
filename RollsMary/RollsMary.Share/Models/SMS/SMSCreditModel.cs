using System;
using RollsMary.Share.Global;

namespace RollsMary.Share.Models.SMS {

    public class SMSCreditModel {
        public long RowID { get; set; }

        public string wAgentCodeIn { get; set; }
        public string wAgentCode { get; set; }
        public string wAgentCode_Display { get; set; }

        private string __wAgentCName = "";

        public string wAgentCName {
            get {
                return wAgentCode + " " + ((wWrittenLang == "HKG" || wEName == "") ? wCName : wEName);
            }
        }

        private string __wCName;
        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }



        private string __wEName;
        public string wEName {
            get {
                return Utils.GetSMSMaskClientName(__wEName);
            }
            set {
                __wEName = value;
            }
        }

        public string wCageCName { get; set; }

        public System.Nullable<decimal> wCreditAmt { get; set; }

        private string __wCreditAmtStr = "";

        public string wCreditAmtStr {
            get {
                string _rtn = "";
                if ((decimal)(wPrevCreditAmt ?? 0) != (decimal)(wCreditAmt ?? 0))
                    _rtn = Func.ConvertSMSDataAmt((decimal)(wPrevCreditAmt ?? 0), (decimal)(wCreditAmt ?? 0), "wCreditAmt", "", "", wWrittenLang) + " " + wCurrCodeDisplay;
                return _rtn;
            }
            set { __wCreditAmtStr = value; }
        }

        public System.Nullable<decimal> wCreditAmtYellow { get; set; }

        private string __wCreditAmtYellowStr = "";

        public string wCreditAmtYellowStr {
            get {
                string _rtn = "";
                if ((decimal)(wPrevCreditAmtYellow ?? 0) != (decimal)(wCreditAmtYellow ?? 0))
                    _rtn = Func.ConvertSMSDataAmt((decimal)(wPrevCreditAmtYellow ?? 0), (decimal)(wCreditAmtYellow ?? 0), "wCreditAmtYellow", wPrevCreditYellow_Type, wCreditYellow_Type, wWrittenLang) + " " + wCurrCodeDisplay;
                return _rtn;
            }
            set { __wCreditAmtYellowStr = value; }
        }

        public System.Nullable<decimal> wCreditAmtForeign { get; set; }

        private string __wCreditAmtForeignStr = "";

        public string wCreditAmtForeignStr {
            get {
                string _rtn = "";
                if ((decimal)(wPrevCreditAmtForeign ?? 0) != (decimal)(wCreditAmtForeign ?? 0))
                    _rtn = Func.ConvertSMSDataAmt((decimal)(wPrevCreditAmtForeign ?? 0), (decimal)(wCreditAmtForeign ?? 0), "wCreditAmtForeign", wPrevCreditForeign_Type, wCreditForeign_Type, wWrittenLang) + " " + wCurrCodeDisplay;
                return _rtn;
            }
            set { __wCreditAmtForeignStr = value; }
        }

        public System.Nullable<decimal> wCashLoanAmt { get; set; }

        private string __wCashLoanAmtStr = "";

        public string wCashLoanAmtStr {
            get {
                string _rtn = "";
                if ((decimal)(wPrevCashLoanAmt ?? 0) != (decimal)(wCashLoanAmt ?? 0))
                    _rtn = Func.ConvertSMSDataAmt((decimal)(wPrevCashLoanAmt ?? 0), (decimal)(wCashLoanAmt ?? 0), "wCashLoanAmt", "", "", wWrittenLang) + " " + wCurrCodeDisplay;
                return _rtn;
            }
            set { __wCashLoanAmtStr = value; }
        }

        public System.Nullable<decimal> wCreditCapitalAmt { get; set; }

        private string __wCreditCapitalAmtStr = "";

        public string wCreditCapitalAmtStr {
            get {
                string _rtn = "";
                if ((decimal)(wPrevCreditCapitalAmt ?? 0) != (decimal)(wCreditCapitalAmt ?? 0))
                    _rtn = Func.ConvertSMSDataAmt((decimal)(wPrevCreditCapitalAmt ?? 0), (decimal)(wCreditCapitalAmt ?? 0), "wCreditCapitalAmt", "", "", wWrittenLang) + " " + wCurrCodeDisplay;
                return _rtn;
            }
            set { __wCreditCapitalAmtStr = value; }
        }

        public System.Nullable<decimal> wCapitalAmt { get; set; }

        private string __wCapitalAmtStr = "";

        public string wCapitalAmtStr {
            get {
                string _rtn = "";
                if ((decimal)(wPrevCapitalAmt ?? 0) != (decimal)(wCapitalAmt ?? 0))
                    _rtn = Func.ConvertSMSDataAmt((decimal)(wPrevCapitalAmt ?? 0), (decimal)(wCapitalAmt ?? 0), "wCapitalAmt", "", "", wWrittenLang) + " " + wCurrCodeDisplay;
                return _rtn;
            }
            set { __wCapitalAmtStr = value; }
        }

        public System.Nullable<decimal> wMthInterestAmt { get; set; }

        private string __wMthInterestAmtStr = "";

        public string wMthInterestAmtStr {
            get {
                string _rtn = "";
                if ((decimal)(wPrevMthInterestAmt ?? 0) != (decimal)(wMthInterestAmt ?? 0))
                    _rtn = Func.ConvertSMSDataAmt((decimal)(wPrevMthInterestAmt ?? 0), (decimal)(wMthInterestAmt ?? 0), "wMthInterestAmt", "", "", wWrittenLang) + " " + wCurrCodeDisplay;
                return _rtn;
            }
            set { __wMthInterestAmtStr = value; }
        }

        public System.Nullable<decimal> wMasterCasinoCreditAmt { get; set; }

        private string __wMasterCasinoCreditAmtStr = "";

        public string wMasterCasinoCreditAmtStr {
            get {
                string _rtn = "";
                if ((decimal)(wPrevMasterCasinoCreditAmt ?? 0) != (decimal)(wMasterCasinoCreditAmt ?? 0))
                    _rtn = Func.ConvertSMSDataAmt((decimal)(wPrevMasterCasinoCreditAmt ?? 0), (decimal)(wMasterCasinoCreditAmt ?? 0), "wMasterCasinoCreditAmt", "", "", wWrittenLang) + " " + wCurrCodeDisplay;
                return _rtn;
            }
            set { __wMasterCasinoCreditAmtStr = value; }
        }

        public System.Nullable<decimal> wPrevCreditAmt { get; set; }

        public System.Nullable<decimal> wPrevCreditAmtYellow { get; set; }

        public System.Nullable<decimal> wPrevCreditAmtForeign { get; set; }

        public System.Nullable<decimal> wPrevCashLoanAmt { get; set; }

        public System.Nullable<decimal> wPrevCreditCapitalAmt { get; set; }

        public System.Nullable<decimal> wPrevCapitalAmt { get; set; }

        public System.Nullable<decimal> wPrevMthInterestAmt { get; set; }

        public System.Nullable<decimal> wPrevMasterCasinoCreditAmt { get; set; }

        public string wType { get; set; }

        public System.Nullable<int> wCreditDay { get; set; }

        public string wRemark { get; set; }

        public string wStatus { get; set; }

        public DateTime wUpdDt { get; set; }

        public string wUpdByCName { get; set; }

        public string wUsrID { get; set; }

        public string wCreditForeign_Type { get; set; }

        public string wCreditYellow_Type { get; set; }

        public string wPrevCreditForeign_Type { get; set; }

        public string wPrevCreditYellow_Type { get; set; }

        public string wIsShare { get; set; }

        public string wCurrCodeCName { get; set; }

        public string wCurrCodeDisplay { get; private set; }

        public string _wCurrCode { get; set; }
        public string wCurrCode { get { return _wCurrCode; } set { _wCurrCode = value; wCurrCodeDisplay = _wCurrCode?.ToSMSLvl3Tag(); } }

        public string wWrittenLang { get; set; }
        public string wAgentLine { get; set; }
        public string wAuthByUsrId { get; set; }
        public string wAuthByCName { get; set; }
    }
}