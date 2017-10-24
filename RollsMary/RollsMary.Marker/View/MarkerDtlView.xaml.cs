using RollsMary.Base.View;


namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for MarkerDtlView.xaml
    /// </summary>
    public partial class MarkerDtlView : BaseCore {
        public MarkerDtlView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerDtl(null);
            InitializeComponent();
        }

        public MarkerDtlView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MarkerDtl(null);
        }
    }
}
