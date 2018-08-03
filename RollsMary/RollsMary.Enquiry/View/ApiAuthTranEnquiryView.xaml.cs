using RollsMary.Base.View;

namespace RollsMary.Enquiry.View {
    /// <summary>
    /// Interaction logic for ApiAuthTranEnquiryView.xaml
    /// </summary>
    public partial class ApiAuthTranEnquiryView : BaseCore {


        public ApiAuthTranEnquiryView() {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.ApiAuthTranEnquiry(null);
            InitializeComponent();
        }

        public ApiAuthTranEnquiryView(string pKey = null) {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.ApiAuthTranEnquiry(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ApiAuthTranEnquiry(null);
        }
    }
}
