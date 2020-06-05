using RollsMary.Base.View;

namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOperateDtlSMSResendView.xaml
    /// </summary>
    public partial class PopupOperateDtlSMSResendView : BaseCore {
        public PopupOperateDtlSMSResendView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateDtlSMSResend(null);
            InitializeComponent();
        }

        public PopupOperateDtlSMSResendView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateDtlSMSResend(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateDtlSMSResend(null);
        }
    }
}
