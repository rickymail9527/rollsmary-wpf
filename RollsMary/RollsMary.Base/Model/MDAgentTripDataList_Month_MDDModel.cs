using System.Collections.Generic;
using System.ComponentModel;
using System.Windows;
using System.Windows.Media.Imaging;

namespace RollsMary.Base.Model {
    public class MDAgentTripDataList_Month_MDDModel : INotifyPropertyChanged {


        public long RowID { get; set; }
        public string wAgentCodeIn { get; set; }
        public string wAgentCode_Display { get; set; }
        public string wCName { get; set; }
        public string wNickName { get; set; }
        public string wTripTitle { get; set; }
        public string wTripDateStr { get; set; }
        public string wTripType { get; set; }
        public string wReason { get; set; }
        public string wReasonStr { get; set; }

        public bool VisReason_H { get; set; }

        public bool VisReason_L { get; set; }

        public bool VisReason_N { get; set; }
        public string wTripDateStrForDtl { get; set; }
        public BitmapImage wPhoto { get; set; }

        public string wTripTitleLstStr { get; set; }

        public string wTripDateLstStr { get; set; }

        public string wTripTypeLstStr { get; set; }
        public string wTripDateStrForDtlLstStr { get; set; }
        public List<long> wTripRIDLst { get; set; }

        public List<MDAgentTripSubTtlModel> MDAgentTripSubTtlList { get; set; }

        private bool _IsShowSubAgentTrip = false;
        public bool IsShowSubAgentTrip {
            get { return _IsShowSubAgentTrip; }
            set {
                _IsShowSubAgentTrip = value;
                OnPropertyChanged("IsShowSubAgentTrip");
            }
        }

        private Visibility _IsBtnShowDown = Visibility.Visible;
        public Visibility IsBtnShowDown {
            get { return _IsBtnShowDown; }
            set {
                _IsBtnShowDown = value;
                OnPropertyChanged("IsBtnShowDown");
            }
        }
        private Visibility _IsBtnShowUp = Visibility.Collapsed;
        public Visibility IsBtnShowUp {
            get { return _IsBtnShowUp; }
            set {
                _IsBtnShowUp = value;
                OnPropertyChanged("IsBtnShowUp");
            }
        }

        private BitmapImage _wMDBossPhotoImage;
        public BitmapImage wMDBossPhotoImage {
            get {

                return _wMDBossPhotoImage;
            }
            set {
                _wMDBossPhotoImage = value;
                OnPropertyChanged("wMDBossPhotoImage");
            }
        }

        public string wPhotoStrokeColor { get; set; }

        public string wHasMDBoss { get; set; }


        public string wMDFontColor { get; set; }

        public string wMDBossCName { get; set; }

        public string wMDBossNickName { get; set; }







        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }

    }
}
