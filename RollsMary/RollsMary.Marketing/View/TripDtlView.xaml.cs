using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for TripDtlView.xaml
    /// </summary>
    public partial class TripDtlView : BaseCore {
        public TripDtlView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.TripDtlView(null);
            InitializeComponent();
        }
        public TripDtlView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.TripDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.TripDtlView(null);
        }
    }
}
