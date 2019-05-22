namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Description for PopupSMSOperationView.
    /// </summary>
    public partial class PopupSMSOperationView : BaseCore {
        /// <summary>
        /// Initializes a new instance of the ReportOperationView class.
        /// </summary>
        public PopupSMSOperationView() {
            InitializeComponent();
            this.DataContext = ViewModel.ViewModelLocator.PopupSMSOperation(null);
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSMSOperation(null);
        }
    }
}