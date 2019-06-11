using System;

namespace RollsMary.Share.Models.SMS {
    public class SMSMDMonitorLstDinnerMeetingModel : SMSMDMonitorLstModel {
        public string wYearMthStr { get; set; }

        public int wTtlCnt_Dinner { get; set; }

        public int wContactCnt_Dinner { get; set; }

        public System.Nullable<decimal> wRatio_Dinner { get; set; }

        public System.Nullable<decimal> wContactRatio_Dinner {
            get {
                return Math.Round(wRatio_Dinner.Value * new decimal(100), 0);
            }
        }

        public int wTtlCnt_Meeting { get; set; }

        public int wContactCnt_Meeting { get; set; }

        public System.Nullable<decimal> wRatio_Meeting { get; set; }

        public System.Nullable<decimal> wContactRatio_Meeting {
            get {
                return Math.Round(wRatio_Meeting.Value * new decimal(100), 0);
            }
        }
    }
}
