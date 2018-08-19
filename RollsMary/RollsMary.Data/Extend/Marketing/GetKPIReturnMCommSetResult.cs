using System;
using System.Runtime.Serialization;
using System.Windows;

namespace RollsMary.Data.DataContext.MarketingContext {
    public partial class GetKPIReturnMCommSetResult {
        private string _RecordState = "N";
        private string _YearMth_Year = "";
        private string _YearMth_Month = "";


        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        private Visibility __DeleteVisibility = Visibility.Visible;
        public Visibility DeleteVisibility {
            get {
                if (!string.IsNullOrEmpty(wYearMth)) {
                    if (int.Parse(wYearMth.Substring(0, 4)) < DateTime.Now.Year) {
                        __DeleteVisibility = System.Windows.Visibility.Collapsed;
                    } else if (int.Parse(wYearMth.Substring(0, 4)) == DateTime.Now.Year
                                && int.Parse(wYearMth.Substring(4, 2)) <= DateTime.Now.Month) {
                        __DeleteVisibility = System.Windows.Visibility.Collapsed;
                    }
                }
                return __DeleteVisibility;
            }
            set {
                __DeleteVisibility = value;

            }
        }

        public string YearMth_Year {
            get {
                if (!string.IsNullOrEmpty(wYearMth)) {
                    _YearMth_Year = wYearMth.Substring(0, 4);
                }

                return _YearMth_Year;

            }
            set { _YearMth_Year = value; }
        }

        public string YearMth_Month {
            get {
                if (!string.IsNullOrEmpty(wYearMth)) {
                    _YearMth_Month = wYearMth.Substring(4, 2);
                }
                return _YearMth_Month;
            }
            set { _YearMth_Month = value; }
        }

    }
}
