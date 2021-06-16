using RollsMary.Base.View;

namespace RollsMary.Enquiry.View {
    /// <summary>
    /// Interaction logic for SMSEnquiryView.xaml
    /// </summary>
    public partial class SMSEnquiryView : BaseCore {
        public SMSEnquiryView() {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.SMSEnquiry(null);
            InitializeComponent();
        }

        public SMSEnquiryView(string pKey = null) {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.SMSEnquiry(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SMSEnquiry(null);
        }
    }
}
