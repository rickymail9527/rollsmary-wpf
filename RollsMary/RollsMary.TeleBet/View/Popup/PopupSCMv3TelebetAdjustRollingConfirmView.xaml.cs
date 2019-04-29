using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSCMv3TelebetAdjustRollingConfirmView.xaml
    /// </summary>
    public partial class PopupSCMv3TelebetAdjustRollingConfirmView : BaseCore {
        public PopupSCMv3TelebetAdjustRollingConfirmView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetAdjustRollingConfirm(null);
            InitializeComponent();
        }

        public PopupSCMv3TelebetAdjustRollingConfirmView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetAdjustRollingConfirm(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetAdjustRollingConfirm(null);
        }
    }
}
