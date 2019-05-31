using RollsMary.Base.View;

namespace RollsMary.Enquiry.View {
    /// <summary>
    /// Description for CompanyLst.
    /// </summary>
    public partial class RollingEnquiryView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyLst class.
        /// </summary>
        public RollingEnquiryView() {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.RollingEnquiry(null);
            InitializeComponent();
        }

        public RollingEnquiryView(string pKey = null) {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.RollingEnquiry(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RollingEnquiry(null);
        }
    }
}