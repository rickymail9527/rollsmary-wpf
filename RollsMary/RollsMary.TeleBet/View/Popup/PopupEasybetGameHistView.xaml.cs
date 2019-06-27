using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupEasybetGameHistView.xaml
    /// </summary>
    public partial class PopupEasybetGameHistView : BaseCore {
        public PopupEasybetGameHistView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupEasybetGameHist(null);
            InitializeComponent();
        }

        public PopupEasybetGameHistView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupEasybetGameHist(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupEasybetGameHist(null);
        }
    }
}
