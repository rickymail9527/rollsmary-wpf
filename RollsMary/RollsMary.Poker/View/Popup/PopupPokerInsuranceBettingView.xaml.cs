using RollsMary.Base.View;


namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOperateTableHisView.xaml
    /// </summary>
    public partial class PopupPokerInsuranceBettingView : BaseCore {
        public PopupPokerInsuranceBettingView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerInsuranceBettingView(null);
            InitializeComponent();
        }

        public PopupPokerInsuranceBettingView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerInsuranceTranEditView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerInsuranceTranEditView(null);
        }
    }
}
