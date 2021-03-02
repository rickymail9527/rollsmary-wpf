
namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupIVRView.
    /// </summary>
    public partial class PopupIVRDirectCallView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupIVRView class.
        /// </summary>
        public PopupIVRDirectCallView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupIVRDirectCall(null);
            InitializeComponent();
        }

        public PopupIVRDirectCallView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupIVRDirectCall(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupIVRDirectCall(null);
        }
    }
}
