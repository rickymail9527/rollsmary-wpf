using System.Windows.Media;

namespace RollsMary.Master.MasterService {
    public partial class GetSpecialSMSWorkLstResult {
        private bool _wIsSelected = false;
        private bool _wEnableEdit = true;

        public bool wEnableEditBtn {
            get { return wStatus == 'A'; }
        }

        public bool wIsSelected {
            get { return _wIsSelected; }
            set {
                _wIsSelected = value;
                RaisePropertyChanged("wIsSelected");
            }
        }

        public bool wEnableEdit {
            get { return _wEnableEdit; } // Using IsReadOnly at xaml
            set {
                _wEnableEdit = value;
                RaisePropertyChanged("wEnableEdit");
                RaisePropertyChanged("wMsgContentColor");
                RaisePropertyChanged("wMsgBorderColor");
            }
        }

        public Brush wMsgContentColor {
            get {
                return wEnableEdit == true ? Brushes.DimGray : Brushes.Black;
            }
        }

        public Brush wMsgBorderColor {
            get {
                return wEnableEdit == true ? Brushes.DarkGray : Brushes.Green;
            }
        }
    }
}
