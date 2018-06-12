using System;
using System.ComponentModel;

namespace RollsMary.IISMonitorModel.DataContext {
    public partial class GetOfflineTranLstResult : INotifyPropertyChanged {
        public event PropertyChangedEventHandler PropertyChanged;

        private DateTime? __wStartDateTime;
        public DateTime? wStartDateTime {
            get { return __wStartDateTime; }
            set {
                __wStartDateTime = value;
                NotifyPropertyChanged("wStartDateTime");
            }
        }

        private DateTime? __wEndDateTime;
        public DateTime? wEndDateTime {
            get { return __wEndDateTime; }
            set {
                __wEndDateTime = value;
                NotifyPropertyChanged("wEndDateTime");
            }
        }

        public void NotifyDtlStatusChanged() {
            NotifyPropertyChanged("wDtlStatus");
        }

        private void NotifyPropertyChanged(String info) {
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(info));
        }
    }
}
