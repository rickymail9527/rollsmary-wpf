using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models.SMS {

    public class SMSTelebetFundInModel {
        public long RowID { get; set; }
        public string wAgentCodeIn { get; set; }

        public string wBPlayAgentPortionStr { get; set; }

        public char wBPlayIsSecretPlay { get; set; }

        public string wFundType { get; set; }

        public string wAgentCName { get; set; }

        public string wAgentLine { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wAgentEName { get; set; }

        public string wAgentCode { get; set; }

        public decimal wFundAmt { get; set; }

        public decimal wSettleAmt { get; set; }

        public decimal wAgentTotCustCurTableBal_HKD { get; set; }

        public decimal wAgentTotCustCurTableBal_CNY { get; set; }

        public decimal wAgentTotCustCurTableBal_PHP { get; set; }

        public string wCurrCode { get; set; }

        public string wTelbCustomerID { get; set; }

        public string wCustCName { get; set; }

        public string wCustEName { get; set; }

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

        public string wAgentTotCustCurTableBal {
            get {
                string _rtn = "";

                _rtn = wAgentTotCustCurTableBal_CNY == 0 ? _rtn : _rtn + (Func.FormatAmtWithBillionString(Func.GetValueByBase(wAgentTotCustCurTableBal_CNY), this.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " CNY") + Environment.NewLine;
                _rtn = wAgentTotCustCurTableBal_HKD == 0 ? _rtn : _rtn + (Func.FormatAmtWithBillionString(Func.GetValueByBase(wAgentTotCustCurTableBal_HKD), this.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " HKD") + Environment.NewLine;
                _rtn = wAgentTotCustCurTableBal_PHP == 0 ? _rtn : _rtn + (Func.FormatAmtWithBillionString(Func.GetValueByBase(wAgentTotCustCurTableBal_PHP), this.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " HKD") + Environment.NewLine;

                return _rtn;
            }
            set { wAgentTotCustCurTableBal = value; }
        }
    }
}