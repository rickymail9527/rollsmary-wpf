namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupMessageView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupMessage class.
        /// </summary>
        public PopupMessageView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMessage(null);
            InitializeComponent();
        }

        public PopupMessageView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMessage(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupMessage(null);
        }

    }
}