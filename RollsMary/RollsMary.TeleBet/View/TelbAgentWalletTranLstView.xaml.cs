using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelbAgentWalletTranLstView.xaml
    /// </summary>
    public partial class TelbAgentWalletTranLstView :  BaseCore {
        public TelbAgentWalletTranLstView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbAgentWalletTranLst(null);
            InitializeComponent();
        }
        public TelbAgentWalletTranLstView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbAgentWalletTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbAgentWalletTranLst(null);
        }

    }
}
