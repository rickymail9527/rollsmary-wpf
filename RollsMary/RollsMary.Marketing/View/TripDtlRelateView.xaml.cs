using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for TripDtlRelateView.xaml
    /// </summary>
    public partial class TripDtlRelateView : BaseCore {
        public TripDtlRelateView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.TripDtlRelateView(null);
            InitializeComponent();
        }
        public TripDtlRelateView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.TripDtlRelateView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.TripDtlRelateView(null);
        }
    }
}
