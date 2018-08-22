using System;

namespace RollsMary.Share.Models.SMS {
    public class SMSMDMonitorLstNotStandardContactModel : SMSMDMonitorLstModel {
        public string wYearMthStr { get; set; }

        public int wTtlCnt { get; set; }

        public int wContactCnt { get; set; }

        public System.Nullable<decimal> wRatio { get; set; }

        public System.Nullable<decimal> wContactRatio {
            get {
                return Math.Round(wRatio.Value * new decimal(100), 0);
            }
        }
    }
}
