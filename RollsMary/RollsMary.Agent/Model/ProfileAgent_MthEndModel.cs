using System.ComponentModel;

namespace RollsMary.Agent.Model {
    public class ProfileAgent_MthEndModel : INotifyPropertyChanged {
        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                _wAgentCodeIn = value;
                OnPropertyChanged("wAgentCodeIn");
            }
        }

        private string _wAgentCode_Old;
        public string wAgentCode_Old {
            get { return _wAgentCode_Old; }
            set {
                _wAgentCode_Old = value;
                OnPropertyChanged("wAgentCode_Old");
            }
        }

        private string _wAgentCode_Display;
        public string wAgentCode_Display {
            get { return _wAgentCode_Display; }
            set {
                _wAgentCode_Display = value;
                OnPropertyChanged("wAgentCode_Display");
            }
        }

        private string _wSetType;
        public string wSetType {
            get { return _wSetType; }
            set {
                _wSetType = value;
                OnPropertyChanged("wSetType");
            }
        }

        private string _wRegionGrp;
        public string wRegionGrp {
            get { return _wRegionGrp; }
            set {
                _wRegionGrp = value;
                OnPropertyChanged("wRegionGrp");
            }
        }

        private string _wCashGrade;
        public string wCashGrade {
            get { return _wCashGrade; }
            set {
                _wCashGrade = value;
                OnPropertyChanged("wCashGrade");
            }
        }

        private decimal? _wCash_CommAdj;
        public decimal? wCash_CommAdj {
            get { return _wCash_CommAdj; }
            set {
                _wCash_CommAdj = value;
                OnPropertyChanged("wCash_CommAdj");
            }
        }

        private decimal? _wCash_PointAdj;
        public decimal? wCash_PointAdj {
            get { return _wCash_PointAdj; }
            set {
                _wCash_PointAdj = value;
                OnPropertyChanged("wCash_PointAdj");
            }
        }

        private string _wMarkerGrade;
        public string wMarkerGrade {
            get { return _wMarkerGrade; }
            set {
                _wMarkerGrade = value;
                OnPropertyChanged("wMarkerGrade");
            }
        }

        private decimal? _wMarker_CommAdj;
        public decimal? wMarker_CommAdj {
            get { return _wMarker_CommAdj; }
            set {
                _wMarker_CommAdj = value;
                OnPropertyChanged("wMarker_CommAdj");
            }
        }

        private decimal? _wMarker_PointAdj;
        public decimal? wMarker_PointAdj {
            get { return _wMarker_PointAdj; }
            set {
                _wMarker_PointAdj = value;
                OnPropertyChanged("wMarker_PointAdj");
            }
        }

        private string _wExcludeAgentList;
        public string wExcludeAgentList {
            get { return _wExcludeAgentList; }
            set {
                _wExcludeAgentList = value;
                OnPropertyChanged("wExcludeAgentList");
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}
