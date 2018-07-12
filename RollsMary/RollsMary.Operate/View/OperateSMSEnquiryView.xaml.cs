using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateSMSEnquiryView.xaml
    /// </summary>
    public partial class OperateSMSEnquiryView : BaseCore {
        public OperateSMSEnquiryView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateSMSEnquiry(null);
            InitializeComponent();
        }

        public OperateSMSEnquiryView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateSMSEnquiry(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateSMSEnquiry(null);
        }
    }
}
