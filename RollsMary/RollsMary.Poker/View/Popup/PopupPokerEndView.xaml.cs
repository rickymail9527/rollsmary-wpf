using RollsMary.Base.View;


namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOperateTableHisView.xaml
    /// </summary>
    public partial class PopupPokerEndView : BaseCore {
        public PopupPokerEndView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerEndView(null);
            InitializeComponent();
        }

        public PopupPokerEndView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerEndView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerEndView(null);
        }
    }
}
