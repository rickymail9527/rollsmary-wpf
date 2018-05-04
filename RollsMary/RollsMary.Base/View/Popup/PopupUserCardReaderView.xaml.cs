namespace RollsMary.Base.View.Popup {

    public partial class PopupUserCardReaderView : BaseCore {

        public PopupUserCardReaderView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupUserCardReader(null);
            InitializeComponent();
        }

        public PopupUserCardReaderView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupUserCardReader(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupUserCardReader(null);
        }
    }
}