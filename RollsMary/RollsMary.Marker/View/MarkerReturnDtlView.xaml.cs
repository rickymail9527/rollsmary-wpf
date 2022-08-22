using RollsMary.Base.View;

namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for MarkerReturnView.xaml
    /// </summary>
    public partial class MarkerReturnDtlView : BaseCore {
        public MarkerReturnDtlView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerReturnDtl(null);
            InitializeComponent();
        }

        public MarkerReturnDtlView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.MarkerReturnDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MarkerReturnDtl(null);
        }
    }
}
