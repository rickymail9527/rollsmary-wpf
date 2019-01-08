using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSCMv3TelbWalletTranView.xaml
    /// </summary>
    public partial class PopupSCMv3TelbWalletTranView : BaseCore {
        public PopupSCMv3TelbWalletTranView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelbWalletTran(null);
            InitializeComponent();
        }

        public PopupSCMv3TelbWalletTranView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelbWalletTran(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelbWalletTran(null);
        }
    }
}
