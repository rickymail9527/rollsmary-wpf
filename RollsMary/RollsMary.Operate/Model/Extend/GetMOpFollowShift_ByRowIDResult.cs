using System;

namespace RollsMary.Operate.OperateDbService {
    public partial class GetMOpFollowShift_ByRowIDResult {
        public bool IsTimeEnable {
            get {
                if (wIsUnlimited == "Y") {
                    return false;
                }

                return true;
            }
        }

        public bool wIsUnlimitedBool {
            get {
                if (wIsUnlimited == "Y") {
                    return true;
                }
                return false;
            }
            set {
                wIsUnlimited = value ? "Y" : "N";
                if (wIsUnlimited == "Y") {
                    //wStartTime = new System.TimeSpan(0, 0, 0);
                    wEndTime = new System.TimeSpan(0, 0, 0);
                }
                RaisePropertyChanged("IsTimeEnable");
                //RaisePropertyChanged("wStartDateTime");
                RaisePropertyChanged("wEndDateTime");
            }
        }

        public DateTime wStartDateTime {
            get {
                return new DateTime(DateTime.Now.Year, DateTime.Now.Month, DateTime.Now.Day, wStartTime.Hours, wStartTime.Minutes, 0);
            }
            set {
                wStartTime = new TimeSpan(value.Hour, value.Minute, 0);
            }
        }

        public DateTime wEndDateTime {
            get {
                return new DateTime(DateTime.Now.Year, DateTime.Now.Month, DateTime.Now.Day, wEndTime == null ? 0 : wEndTime.Value.Hours, wEndTime == null ? 0 : wEndTime.Value.Minutes, 0);
            }
            set {
                wEndTime = new TimeSpan(value.Hour, value.Minute, 0);
            }
        }
    }
}
