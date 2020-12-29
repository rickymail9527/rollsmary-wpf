namespace RollsMary.Store.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupMessageConfirmCashOutView : Base.View.BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupMessage class.
        /// </summary>
        public PopupMessageConfirmCashOutView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.PopupMessageConfirmCashOut(null);
            InitializeComponent();
        }

        public PopupMessageConfirmCashOutView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.PopupMessageConfirmCashOut(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupMessageConfirmCashOut(null);
        }

    }
}