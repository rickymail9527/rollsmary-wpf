using System.Runtime.Serialization;
using System.Windows;

namespace RollsMary.Data.DataContext.MarketingContext {
    public partial class GetKPIRoleCommSetResult {

        private string _RecordState = "N";
        private Visibility _DeleteVisibility = Visibility.Hidden;

        private string _YearMth_Year = "N";
        private string _YearMth_Month = "N";

        private bool _wEnableEdit = true;

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }


        [DataMember]
        public Visibility DeleteVisibility {
            get { return _DeleteVisibility; }
            set { _DeleteVisibility = value; }
        }

        [DataMember]
        public string YearMth_Year {
            get { return wYearMth == null ? "" : wYearMth.Substring(0, 4); }
            set { _YearMth_Year = value; }
        }

        [DataMember]
        public string YearMth_Month {
            get { return wYearMth == null ? "" :  wYearMth.Substring(4, 2); }
            set { _YearMth_Month = value; }
        }

        [DataMember]
        public bool wEnableEdit {
            get { return _wEnableEdit; }
            set { _wEnableEdit = value; }
        }



    }
}
