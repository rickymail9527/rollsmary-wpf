using RollsMary.Base.View;


namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOperateTableHisView.xaml
    /// </summary>
    public partial class PopupPokerInsuranceTranEditView : BaseCore {
        public PopupPokerInsuranceTranEditView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerInsuranceTranEditView(null);
            InitializeComponent();
        }

        public PopupPokerInsuranceTranEditView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerInsuranceTranEditView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerInsuranceTranEditView(null);
        }
    }
}
