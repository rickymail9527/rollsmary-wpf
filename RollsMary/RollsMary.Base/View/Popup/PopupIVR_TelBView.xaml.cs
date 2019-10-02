namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupIVR_TelBView.
    /// </summary>
    public partial class PopupIVR_TelBView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupIVR_TelBView class.
        /// </summary>
        public PopupIVR_TelBView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupIVR(null);
            InitializeComponent();
        }

        public PopupIVR_TelBView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupIVR(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupIVR(null);
        }
    }
}