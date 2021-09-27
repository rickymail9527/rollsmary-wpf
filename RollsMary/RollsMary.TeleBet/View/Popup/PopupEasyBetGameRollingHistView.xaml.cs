using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupEasyBetGameRollingHist.xaml
    /// </summary>
    public partial class PopupEasyBetGameRollingHistView : BaseCore {
        public PopupEasyBetGameRollingHistView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupEasyBetGameRollingHist(null);
            InitializeComponent();
        }

        public PopupEasyBetGameRollingHistView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupEasyBetGameRollingHist(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupEasyBetGameRollingHist(null);
        }
    }
}
