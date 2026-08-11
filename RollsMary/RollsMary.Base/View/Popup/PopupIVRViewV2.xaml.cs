namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupIVRViewV2.xaml
    /// </summary>
    public partial class PopupIVRViewV2 : BaseCore {
        public PopupIVRViewV2() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupIVR(null);
            InitializeComponent();
        }

        public PopupIVRViewV2(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupIVR(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupIVR(null);
        }
    }
}
