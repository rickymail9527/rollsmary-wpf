using System;
using System.Runtime.Serialization;
using System.Windows;

namespace RollsMary.Data.DataContext.MarketingContext {
    public partial class GetReturnMCommSetResult {
        private string _RecordState = "N";
        private string _YearMth_Year = "";
        private string _YearMth_Month ="";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        private Visibility __DeleteVisibility = Visibility.Visible;
        public Visibility DeleteVisibility {
            get { return __DeleteVisibility; }
            set {
                __DeleteVisibility = value;
                // RaisePropertyChanged("DeleteVisibility");
            }
        }

        public string YearMth_Year {
            get { return _YearMth_Year; }
            set { _YearMth_Year = value; }
        }

        public string YearMth_Month {
            get { return _YearMth_Month; }
            set { _YearMth_Month = value; }
        }

    }
}
