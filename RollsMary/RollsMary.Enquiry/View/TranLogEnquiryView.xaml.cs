using RollsMary.Base.View;

namespace RollsMary.Enquiry.View {
    /// <summary>
    /// Interaction logic for TranLogEnquiryLstView.xaml
    /// </summary>
    public partial class TranLogEnquiryView : BaseCore {
        public TranLogEnquiryView() {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.TranLogEnquiry(null);
            InitializeComponent();
        }

        public TranLogEnquiryView(string pKey = null) {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.TranLogEnquiry(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TranLogEnquiry(null);
        }
    }
}
