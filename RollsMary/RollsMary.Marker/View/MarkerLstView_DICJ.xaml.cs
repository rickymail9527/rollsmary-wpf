using RollsMary.Base.View;

namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for MarkerLst.xaml
    /// </summary>
    public partial class MarkerLstView_DICJ : BaseCore {
        public MarkerLstView_DICJ() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerLst_DICJ(null);
            InitializeComponent();
        }

        public MarkerLstView_DICJ(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerLst_DICJ(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MarkerLst_DICJ(null);
        }
    }
}
