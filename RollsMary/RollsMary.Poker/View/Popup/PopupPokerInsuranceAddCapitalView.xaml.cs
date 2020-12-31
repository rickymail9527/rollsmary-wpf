using RollsMary.Base.View;


namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOperateTableHisView.xaml
    /// </summary>
    public partial class PopupPokerInsuranceAddCapitalView : BaseCore {
        public PopupPokerInsuranceAddCapitalView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerInsuranceAddCapitalView(null);
            InitializeComponent();
        }

        public PopupPokerInsuranceAddCapitalView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerInsuranceAddCapitalView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerInsuranceAddCapitalView(null);
        }
    }
}
