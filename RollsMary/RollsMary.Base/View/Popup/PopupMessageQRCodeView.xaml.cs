namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupMessageQRCodeView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupMessage class.
        /// </summary>
        public PopupMessageQRCodeView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMessageQRCode(null);
            InitializeComponent();
        }

        public PopupMessageQRCodeView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMessageQRCode(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupMessageQRCode(null);
        }

    }
}