using RollsMary.Base.View;

namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Interaction logic for PopupPokerCentreConfirmView.xaml
    /// </summary>
    public partial class PopupPokerCentreConfirmView : BaseCore {
        public PopupPokerCentreConfirmView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerCentreConfirmViewModel(null);
            InitializeComponent();
        }

        public PopupPokerCentreConfirmView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerCentreConfirmViewModel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerCentreConfirmViewModel(null);
        }
    }
}
