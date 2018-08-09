using RollsMary.Base.View;


namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for MarkerDtlV2_DICJView.xaml
    /// </summary>
    public partial class MarkerDtlV2_DICJView : BaseCore {
        public MarkerDtlV2_DICJView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerDtlV2_DICJ(null);
            InitializeComponent();
        }

        public MarkerDtlV2_DICJView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerDtlV2_DICJ(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MarkerDtlV2_DICJ(null);
        }
    }
}
