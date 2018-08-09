namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class PopupAgentRelateView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>
        public PopupAgentRelateView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupAgentRelate(null);
            InitializeComponent();
        }
        public PopupAgentRelateView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupAgentRelate(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentRelate(null);
        }

    }
}