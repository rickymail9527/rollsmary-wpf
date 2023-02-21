using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSCMv3TeleBetGameRollingHistView.xaml
    /// </summary>
    public partial class PopupSCMv3TeleBetGameRollingHistView : BaseCore {
        public PopupSCMv3TeleBetGameRollingHistView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TeleBetGameRollingHist(null);
            InitializeComponent();
        }

        public PopupSCMv3TeleBetGameRollingHistView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TeleBetGameRollingHist(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TeleBetGameRollingHist(null);
        }
    }
}
