using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSCMv3TelbCageBuyChipView.xaml
    /// </summary>
    public partial class PopupSCMv3TelbCageBuyChipView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirm class.
        /// </summary>
        public PopupSCMv3TelbCageBuyChipView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelbCageBuyChip(null);
            InitializeComponent();
        }

        public PopupSCMv3TelbCageBuyChipView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelbCageBuyChip(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelbCageBuyChip(null);
        }
    }
}
