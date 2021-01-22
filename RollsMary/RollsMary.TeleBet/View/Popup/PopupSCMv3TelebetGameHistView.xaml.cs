using RollsMary.Base.View;


namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSCMv3TelebetGameHistView.xaml
    /// </summary>
    public partial class PopupSCMv3TelebetGameHistView : BaseCore {
        public PopupSCMv3TelebetGameHistView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetGameHist(null);
            InitializeComponent();
        }

        public PopupSCMv3TelebetGameHistView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetGameHist(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetGameHist(null);
        }
    }
}
