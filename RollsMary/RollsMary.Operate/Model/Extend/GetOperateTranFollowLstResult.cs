using System.ComponentModel;
using System.Windows;

namespace RollsMary.Operate.OperateDbService {
    public partial class GetOperateTranFollowLstResult : INotifyPropertyChanged {
        private bool _wIsCheck;
        public bool wIsCheck {
            get { return _wIsCheck; }
            set {
                _wIsCheck = value;
                PropertyChanged(this, new PropertyChangedEventArgs("wIsCheck"));
            }
        }

        public bool wIsGroup { get; set; }
        public bool wAlternationIndex { get; set; }
        public Visibility wIsShowButton { get; set; }
        public Visibility wShowSigh_Y {
            get {
                if (wHasReject == "Y") {
                    return Visibility.Visible;
                }
                return Visibility.Collapsed;
            }
        }
        public Visibility wShowSigh_N {
            get {
                if (wHasReject == "Y") {
                    return Visibility.Collapsed;
                }
                return Visibility.Visible;
            }
        }
        public Visibility wShowHasNewOpTableHis_Y {
            get {
                if (wHasNewOpTableHis == "Y") {
                    return Visibility.Visible;
                }
                return Visibility.Collapsed;
            }
        }
        public Visibility wShowHasNewOpTableHis_N {
            get {
                if (wHasNewOpTableHis == "Y") {
                    return Visibility.Collapsed;
                }
                return Visibility.Visible;
            }
        }

        public string wFollowStatusColor {
            get {
                if (wStatus == "OS" || wStatus == "ASSIGNING") {
                    return "Orange";
                } else if (wStatus == "UN_ASSIGN" || wStatus == "ALL_REJECT" || wStatus == "REJECT") {
                    return "Red";
                } else {
                    return "Green";
                }
            }
        }
    }
}
