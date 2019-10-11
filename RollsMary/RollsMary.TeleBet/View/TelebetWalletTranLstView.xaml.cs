using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelebetWalletTranLstView.xaml
    /// </summary>
    public partial class TelebetWalletTranLstView : BaseCore {
        public TelebetWalletTranLstView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetWalletTranLst(null);
            InitializeComponent();
        }

        public TelebetWalletTranLstView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetWalletTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetWalletTranLst(null);
        }
    }
}
