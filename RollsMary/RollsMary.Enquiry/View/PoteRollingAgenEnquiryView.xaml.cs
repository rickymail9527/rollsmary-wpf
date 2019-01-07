using RollsMary.Base.View;

namespace RollsMary.Enquiry.View {
    /// <summary>
    /// Interaction logic for PoteRollingAgenEnquiryView.xaml
    /// </summary>
    public partial class PoteRollingAgenEnquiryView : BaseCore {
        public PoteRollingAgenEnquiryView() {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.PoteRollingAgenEnquiry(null);
            InitializeComponent();
        }

        public PoteRollingAgenEnquiryView(string pKey = null) {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.PoteRollingAgenEnquiry(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PoteRollingAgenEnquiry(null);
        }
    }
}
