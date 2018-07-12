namespace RollsMary.Store.StoreService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class GetAgentChipsByCageResult {


        public bool _VisDtl = false;

        public bool VisDtl {
            get { return _VisDtl; }
            set {
                _VisDtl = value;
                RaisePropertyChanged("VisDtl");
            }
        }

        public bool _IsSelected = false;

        public bool wIsSelected {
            get { return _IsSelected; }
            set {
                _IsSelected = value;
                RaisePropertyChanged("wIsSelected");
            }
        }
    }
}