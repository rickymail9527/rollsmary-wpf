using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for SMSRecoveryLstView.xaml
    /// </summary>
    public partial class SMSRecoveryLstView : BaseCore {
        public SMSRecoveryLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.SMSRecoveryLst(null);
            InitializeComponent();
        }
        public SMSRecoveryLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.SMSRecoveryLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SMSRecoveryLst(null);
        }
    }
}
