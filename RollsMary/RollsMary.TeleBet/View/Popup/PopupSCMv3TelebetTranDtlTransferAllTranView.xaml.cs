using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSCMv3TelebetTranDtlTransferAllTranView.xaml
    /// </summary>
    public partial class PopupSCMv3TelebetTranDtlTransferAllTranView : BaseCore {
        public PopupSCMv3TelebetTranDtlTransferAllTranView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetTranDtlTransferAllTran(null);
            InitializeComponent();
        }

        public PopupSCMv3TelebetTranDtlTransferAllTranView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetTranDtlTransferAllTran(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetTranDtlTransferAllTran(null);
        }
    }
}
