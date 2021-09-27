using RollsMary.Share.Resources;
using System;

namespace RollsMary.Enquiry.EnquiryService {
    public partial class GetCiscoActionHistory_EnquiryResult {


        private string __wDurationStr;
        public string wDurationStr {
            get {
                if (wDurationField == null) {
                    return string.Empty;
                }
                TimeSpan s = new TimeSpan(0, 0, wDurationField ?? 0);
                if (s.Hours > 0) {
                    __wDurationStr = string.Format("{0}{1}{2}{3}{4}{5}", s.Hours, Lang.txtHours, s.Minutes, Lang.txtMinutes, s.Seconds, Lang.txtSeconds);
                } else if (s.Hours <= 0 && s.Minutes > 0) {
                    __wDurationStr = string.Format("{0}{1}{2}{3}", s.Minutes, Lang.txtMinutes, s.Seconds, Lang.txtSeconds);

                } else {
                    __wDurationStr = string.Format("{0}{1}", s.Seconds, Lang.txtSeconds);

                }
                return __wDurationStr;
            }

        }

        private bool __IsDtlBtnVisible;
        public bool IsDtlBtnVisible
        {
            get
            {          
                if (wDeviceField == "PITPAD" || string.IsNullOrEmpty(wRequest_GuidField) == true)
                {
                    __IsDtlBtnVisible = false;
                }
                else
                {
                    __IsDtlBtnVisible = true;
                }
                return __IsDtlBtnVisible;
            }

        }

        //private string __wStatusDatetimeStr;
        //public string wStatusDatetimeStr {
        //    get {
        //        __wStatusDatetimeStr = wStatus_Datetime.ToString("yyyy-MM-dd");
        //        return __wStatusDatetimeStr;
        //    }

        //}

        //private string __wAnswerDtStr;
        //public string wAnswerDtStr {
        //    get {
        //        if (wAnswerDt==null) {
        //            return string.Empty;
        //        }
        //        __wAnswerDtStr = wAnswerDt.Value.ToString("HH:mm");
        //        return __wAnswerDtStr;
        //    }

        //}







    }
}
