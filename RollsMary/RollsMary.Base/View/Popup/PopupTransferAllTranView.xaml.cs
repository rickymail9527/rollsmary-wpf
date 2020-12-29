namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupTransferCentre.
    /// </summary>
    public partial class PopupTransferAllTranView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupTransferCentre class.
        /// </summary>
        public PopupTransferAllTranView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupTransferAllTran(null);
            InitializeComponent();
        }

        public PopupTransferAllTranView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupTransferAllTran(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupTransferAllTran(null);
        }
    }
}