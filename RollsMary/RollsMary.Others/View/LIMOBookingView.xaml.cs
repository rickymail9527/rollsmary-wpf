using RollsMary.Base.View;


namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for RemittanceTranDtlView.xaml
    /// </summary>
    public partial class LIMOBookingView : BaseCore {
        public LIMOBookingView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.LIMOBooking(null);
            InitializeComponent();
        }

        public LIMOBookingView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.LIMOBooking(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.LIMOBooking(null);
        }
    }
}
