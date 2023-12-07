using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models.SMS {

    /// <summary>
    ///  轉碼-轉碼按場日結 -股東
    /// </summary>
    public class SMSRollDailyShareModel {
        public string wShareGrp { get; set; }
        public DateTime wCutDate { get; set; }
        public Nullable<decimal> wRolling { get; set; }
        public Nullable<decimal> wCapitalAmt { get; set; }
        public string wWrittenLang { get; set; }

        public string wRollingStr {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wRolling), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
        }

        public string wShareStr {
            get {
                return string.Format(ConstantString.STR_AMT_FORMAT, wCapitalAmt / 10000000);
            }
        }

        public Nullable<decimal> wShareMultiples {
            get { return wRolling / wCapitalAmt; }
        }
    }
}