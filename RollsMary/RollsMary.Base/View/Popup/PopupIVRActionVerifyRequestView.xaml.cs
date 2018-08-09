namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupIVRActionVerifyRequestView.xaml
    /// </summary>
    public partial class PopupIVRActionVerifyRequestView : BaseCore {
        public PopupIVRActionVerifyRequestView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupIVRActionVerifyRequest(null);
            InitializeComponent();
        }

        public PopupIVRActionVerifyRequestView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupIVRActionVerifyRequest(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupIVRActionVerifyRequest(null);
        }
    }
}
