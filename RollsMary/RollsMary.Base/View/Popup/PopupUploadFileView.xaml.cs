namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupUploadFileView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupUploadFileView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupUploadFile(null);
            InitializeComponent();
        }

        public PopupUploadFileView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupUploadFile(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupUploadFile(null);
        }
    }
}