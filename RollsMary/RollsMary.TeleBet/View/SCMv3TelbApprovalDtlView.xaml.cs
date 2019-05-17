using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for SCMv3TelbApprovalDtlView.xaml
    /// </summary>
    public partial class SCMv3TelbApprovalDtlView : BaseCore {
        public SCMv3TelbApprovalDtlView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelbApprovalDtl(null);
            InitializeComponent();
        }

        public SCMv3TelbApprovalDtlView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelbApprovalDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SCMv3TelbApprovalDtl(null);
        }
    }
}
