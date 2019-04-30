using RollsMary.Base.View;


namespace RollsMary.Enquiry.View {
    /// <summary>
    /// Interaction logic for SettleCommisionEnquiry.xaml
    /// </summary>
    public partial class SettleCommisionEnquiryView : BaseCore {
        public SettleCommisionEnquiryView() {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.SettleCommisionEnquiry(null);
            InitializeComponent();
        }

        public SettleCommisionEnquiryView(string pKey = null) {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.SettleCommisionEnquiry(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleCommisionEnquiry(null);
        }
    }
}
