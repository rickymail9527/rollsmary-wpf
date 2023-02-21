using System.ComponentModel;
using System.Windows;

namespace RollsMary.Base.Model {
    public class CRMBarScheduleLst : INotifyPropertyChanged {
        public string wStartDate { get; set; }
        public string wStartTime { get; set; }
        public string wEndDate { get; set; }
        public string wEndTime { get; set; }
        public bool wIsShowEndDateTime { get; set; }
        public bool wIsPast { get; set; }
        public string wType { get; set; }
        public string wTypeImage { get; set; }

        public string wTitle { get; set; }
        public string wDesc { get; set; }
        public string wRemark { get; set; }
        public string wStatus { get; set; }
        public string wStatusColor { get; set; }
        public Visibility wIsInProgress { get; set; }
        public bool wFreeExpandFlag { get; set; }
        public char wIsHiddenPlay { get; set; }

        private bool wIsShowDetail = true;
        public bool IsShowDetail {
            get { return wIsShowDetail; }
            set {
                wIsShowDetail = value;
                OnPropertyChanged("IsShowDetail");
            }
        }

        private bool wIsShowRemark;
        public bool IsShowRemark {
            get { return wIsShowRemark; }
            set {
                wIsShowRemark = value;
                OnPropertyChanged("IsShowRemark");
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}
