using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateSMSEnquiryView.xaml
    /// </summary>
    public partial class OperateSMSResendView : BaseCore {
        public OperateSMSResendView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateSMSResend(null);
            InitializeComponent();
        }

        public OperateSMSResendView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateSMSResend(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateSMSResend(null);
        }
    }
}
