namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupTransferCentre.
    /// </summary>
    public partial class PopupMTBPointExchangeView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupTransferCentre class.
        /// </summary>
        public PopupMTBPointExchangeView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMTBPointExchange(null);
            InitializeComponent();
        }

        public PopupMTBPointExchangeView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMTBPointExchange(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupMTBPointExchange(null);
        }
    }
}
