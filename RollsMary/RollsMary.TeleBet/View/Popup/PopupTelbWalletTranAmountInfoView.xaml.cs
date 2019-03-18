using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupTelbWalletTranAmountInfoView.xaml
    /// </summary>
    public partial class PopupTelbWalletTranAmountInfoView : BaseCore {
        public PopupTelbWalletTranAmountInfoView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupTelbWalletTranAmountInfo(null);
            InitializeComponent();
        }

        public PopupTelbWalletTranAmountInfoView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupTelbWalletTranAmountInfo(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupTelbWalletTranAmountInfo(null);
        }
    }
}
