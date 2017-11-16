using RollsMary.Base.View;

namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for SpecialMarkerLstView.xaml
    /// </summary>
    public partial class SpecialMarkerLstView : BaseCore {
        public SpecialMarkerLstView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.SpecialMarkerLst(null);
            InitializeComponent();
        }

        public SpecialMarkerLstView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.SpecialMarkerLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SpecialMarkerLst(null);
        }
    }
}
