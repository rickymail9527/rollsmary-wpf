using System.Collections.Generic;
using System.ComponentModel;

namespace RollsMary.Base.Model {
    public class MDAgentTripSubTtlModel : INotifyPropertyChanged {


        public long RowID { get; set; }
        public string wTripTitle { get; set; }
        public string wTripDateStrForDtl { get; set; }
        public string wTripDateStr { get; set; }
        public string wTripType { get; set; }

        private bool _VisTravelContent = true;
        public bool VisTravelContent {
            get { return _VisTravelContent; }
            set {
                _VisTravelContent = value;

            }
        }

        public List<MDAgentTripSubList_Month_MDDModel> MDAgentTripSubList { get; set; }


        private bool _IsShowSubAgentTrip = false;
        public bool IsShowSubAgentTrip {
            get { return _IsShowSubAgentTrip; }
            set {
                _IsShowSubAgentTrip = value;
                OnPropertyChanged("IsShowSubAgentTrip");
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}
