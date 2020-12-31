using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelebetWalletTranDtlView.xaml
    /// </summary>
    public partial class TelebetWalletTranDtlView : BaseCore {
        public TelebetWalletTranDtlView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetWalletTranDtl(null);
            InitializeComponent();
        }

        public TelebetWalletTranDtlView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetWalletTranDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetWalletTranDtl(null);
        }
    }
}
