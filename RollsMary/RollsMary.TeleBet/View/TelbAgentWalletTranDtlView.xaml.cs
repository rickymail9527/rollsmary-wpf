using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelbAgentWalletTranDtlView.xaml
    /// </summary>
    public partial class TelbAgentWalletTranDtlView :  BaseCore {
        public TelbAgentWalletTranDtlView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbAgentWalletTranDtl(null);
            InitializeComponent();
        }

        public TelbAgentWalletTranDtlView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbAgentWalletTranDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbAgentWalletTranDtl(null);
        }

    }
}
