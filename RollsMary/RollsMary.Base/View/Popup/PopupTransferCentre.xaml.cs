namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupTransferCentre.
    /// </summary>
    public partial class PopupTransferCentreView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupTransferCentre class.
        /// </summary>
        public PopupTransferCentreView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupTransferCentre(null);
            InitializeComponent();
        }

        public PopupTransferCentreView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupTransferCentre(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupTransferCentre(null);
        }
    }
}