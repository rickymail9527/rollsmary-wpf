namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupMessage_WithActionView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupMessage class.
        /// </summary>
        public PopupMessage_WithActionView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMessage_WithAction(null);
            InitializeComponent();
        }

        public PopupMessage_WithActionView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMessage_WithAction(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupMessage_WithAction(null);
        }

    }
}