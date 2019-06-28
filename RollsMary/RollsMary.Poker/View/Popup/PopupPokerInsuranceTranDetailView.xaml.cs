using RollsMary.Base.View;


namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOperateTableHisView.xaml
    /// </summary>
    public partial class PopupPokerInsuranceTranDetailView : BaseCore {
        public PopupPokerInsuranceTranDetailView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerInsuranceTranDetailView(null);
            InitializeComponent();
        }

        public PopupPokerInsuranceTranDetailView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerInsuranceTranDetailView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerInsuranceTranDetailView(null);
        }
    }
}
