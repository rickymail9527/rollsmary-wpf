using System.Windows.Media;

namespace RollsMary.Store.StoreService {
    public partial class GetGroupMarkerInfo_ByAgentResult {

        private Brush __wWinLossForeground;
        public Brush wWinLossForeground {
            get {
                return __wWinLossForeground;
            }
            set {
                __wWinLossForeground = value;
                RaisePropertyChanged("wWinLossForeground");
            }
        }
    }
}
