using RollsMary.Base.View;


namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for MarkerDtlV2View.xaml
    /// </summary>
    public partial class MarkerDtlV2View : BaseCore {
        public MarkerDtlV2View() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerDtlV2(null);
            InitializeComponent();
        }

        public MarkerDtlV2View(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerDtlV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MarkerDtlV2(null);
        }
    }
}
