using RollsMary.Base.View;

namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for MarkerRoveRefNoLstView.xaml
    /// </summary>
    public partial class MarkerRoveRefNoLstView : BaseCore {
        public MarkerRoveRefNoLstView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerRoveRefNoLst(null);
            InitializeComponent();
        }

        public MarkerRoveRefNoLstView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerRoveRefNoLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MarkerRoveRefNoLst(null);
        }
    }
}
