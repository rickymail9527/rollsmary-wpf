namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupMessageConfirmView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupMessage class.
        /// </summary>
        public PopupMessageConfirmView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMessageConfirm(null);
            InitializeComponent();
        }

        public PopupMessageConfirmView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMessageConfirm(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupMessageConfirm(null);
        }

    }
}