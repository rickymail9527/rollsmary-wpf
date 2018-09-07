namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupCRMUploadFileView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupCRMUploadFileView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupCRMUploadFile(null);
            InitializeComponent();
        }

        public PopupCRMUploadFileView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupCRMUploadFile(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupCRMUploadFile(null);
        }
    }
}