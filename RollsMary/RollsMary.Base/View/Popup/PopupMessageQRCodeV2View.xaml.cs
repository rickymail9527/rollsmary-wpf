namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupMessageQRCodeV2View : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupMessage class.
        /// </summary>
        public PopupMessageQRCodeV2View() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMessageQRCodeV2(null);
            InitializeComponent();
        }

        public PopupMessageQRCodeV2View(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMessageQRCodeV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupMessageQRCodeV2(null);
        }

    }
}