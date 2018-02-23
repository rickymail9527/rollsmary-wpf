using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelbApprovalDtlView.xaml
    /// </summary>
    public partial class TelbApprovalDtlView : BaseCore {
        public TelbApprovalDtlView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbApprovalDtl(null);
            InitializeComponent();
        }

        public TelbApprovalDtlView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbApprovalDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TelbApprovalDtl(null);
        }
    }
}
