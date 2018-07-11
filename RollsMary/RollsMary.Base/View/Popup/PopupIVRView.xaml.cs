namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupIVRView.
    /// </summary>
    public partial class PopupIVRView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupIVRView class.
        /// </summary>
        public PopupIVRView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupIVR(null);
            InitializeComponent();
        }

        public PopupIVRView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupIVR(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupIVR(null);
        }
    }
}