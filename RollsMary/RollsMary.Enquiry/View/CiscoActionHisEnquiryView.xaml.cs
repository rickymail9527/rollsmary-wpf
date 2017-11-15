using RollsMary.Base.View;

namespace RollsMary.Enquiry.View {
    /// <summary>
    /// Interaction logic for CiscoActionHisEnquiryLstView.xaml
    /// </summary>
    public partial class CiscoActionHisEnquiryView : BaseCore {
        public CiscoActionHisEnquiryView() {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.CiscoActionHisEnquiry(null);
            InitializeComponent();
        }

        public CiscoActionHisEnquiryView(string pKey = null) {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.CiscoActionHisEnquiry(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CiscoActionHisEnquiry(null);
        }
    }
}
