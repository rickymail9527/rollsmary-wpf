namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupDeviceSelectorView.xaml
    /// </summary>
    public partial class PopupDeviceSelectorView : BaseCore {
        public PopupDeviceSelectorView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupDeviceSelector(null);
            InitializeComponent();
        }

        public PopupDeviceSelectorView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupDeviceSelector(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupDeviceSelector(null);
        }
    }
}
