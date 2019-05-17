using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for VouQueryView.xaml
    /// </summary>
    public partial class VouDtlLstEnquiryView : BaseCore {
        public VouDtlLstEnquiryView() {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.VouDtlLstEnquiry(null);
            InitializeComponent();
        }

        public VouDtlLstEnquiryView(string pKey = null) {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.VouDtlLstEnquiry(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.VouDtlLstEnquiry(null);
        }
    }
}
