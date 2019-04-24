namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupIVRStatusView.xaml
    /// </summary>
    public partial class PopupIVRStatusView : BaseCore {
        public PopupIVRStatusView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupIVRStatus(null);
            InitializeComponent();
        }

        public PopupIVRStatusView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupIVRStatus(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupIVRStatus(null);
        }
    }
}
