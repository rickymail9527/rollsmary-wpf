using System;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models.SMS {

    public class SMSTelebetFundInModel {
        public long RowID { get; set; }
        public string wAgentCodeIn { get; set; }

        public string wBPlayAgentPortionStr { get; set; }

        public char wBPlayIsSecretPlay { get; set; }

        public string wFundType { get; set; }



        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        public string wAgentLine { get; set; }

        public string wAgentCode_Display { get; set; }



        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }

        public string wAgentCode { get; set; }

        public decimal wFundAmt { get; set; }

        public decimal wSettleAmt { get; set; }

        public decimal wAgentTotCustCurTableBal_HKD { get; set; }

        public decimal wAgentTotCustCurTableBal_CNY { get; set; }

        public decimal wAgentTotCustCurTableBal_PHP { get; set; }

        public string wCurrCode { get; set; }

        public string wTelbCustomerID { get; set; }


        private string __wCustCName;
        public string wCustCName {
            get {
                return Utils.GetSMSMaskClientName(__wCustCName, true);
            }
            set {
                __wCustCName = value;
            }
        }


        private string __wCustEName;
        public string wCustEName {
            get {
                return Utils.GetSMSMaskClientName(__wCustEName, true);
            }
            set {
                __wCustEName = value;
            }
        }

        public string wUsrId { get; set; }

        public string wUpdByCName { get; set; }

        public string wAuthByCName { get; set; }

        public string wAuthByUsrId { get; set; }

        public DateTime wCurDateTime { get; set; }

        public Nullable<DateTime> wUpdDt { get; set; }

        public string wBPlayRefNo { get; set; }

        public string wCageCName { get; set; }

        public string wCageEName { get; set; }

        public string wCageCodeIn { get; set; }

        public int wCompNo { get; set; }

        public DateTime wDate { get; set; }

        public string wDepositor { get; set; }

        public string wGuid { get; set; }

        public string wRefNo { get; set; }

        public string wRemark { get; set; }

        public string wRemarkStr { get; set; }

        public string wWrittenLang { get; set; }

        public string wIsVoid { get; set; }

        private string _wAgentTotCustCurTableBal;
        public string wAgentTotCustCurTableBal {
            get {
                string _rtn = Environment.NewLine;

                _rtn = _rtn + (Func.FormatAmtWithBillionString(Func.GetValueByBase(wAgentTotCustCurTableBal_CNY), this.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " CNY") + Environment.NewLine;
                _rtn = _rtn + (Func.FormatAmtWithBillionString(Func.GetValueByBase(wAgentTotCustCurTableBal_HKD), this.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " HKD") + Environment.NewLine;
                //_rtn = _rtn + (Func.FormatAmtWithBillionString(Func.GetValueByBase(wAgentTotCustCurTableBal_PHP), this.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " PHP") + Environment.NewLine;

                return _rtn;
            }
            set { _wAgentTotCustCurTableBal = value; }
        }
    }
}