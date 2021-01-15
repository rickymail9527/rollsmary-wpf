using RollsMary.Base.View;


namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOperateTableHisView.xaml
    /// </summary>
    public partial class PopupPokerNewsContentDtlView : BaseCore {
        public PopupPokerNewsContentDtlView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerNewsContentDtl(null);
            InitializeComponent();
        }

        public PopupPokerNewsContentDtlView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerNewsContentDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerNewsContentDtl(null);
        }

        private void UcPhotoV2View_Loaded(object sender, System.Windows.RoutedEventArgs e) {

        }
    }
}
