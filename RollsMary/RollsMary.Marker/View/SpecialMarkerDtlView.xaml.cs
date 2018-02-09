using RollsMary.Base.View;

namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for SpecialMarkerDtlView.xaml
    /// </summary>
    public partial class SpecialMarkerDtlView : BaseCore {
        public SpecialMarkerDtlView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.SpecialMarkerDtl(null);
            InitializeComponent();
        }

        public SpecialMarkerDtlView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.SpecialMarkerDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SpecialMarkerDtl(null);
        }
    }
}
