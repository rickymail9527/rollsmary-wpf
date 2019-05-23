using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for SCMv3TelbApprovalInfoView.xaml
    /// </summary>
    public partial class SCMv3TelbApprovalInfoView : BaseCore {
        public SCMv3TelbApprovalInfoView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelbApprovalInfo(null);
            InitializeComponent();
        }

        public SCMv3TelbApprovalInfoView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelbApprovalInfo(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelbApprovalInfo(null);
        }

    }
}

