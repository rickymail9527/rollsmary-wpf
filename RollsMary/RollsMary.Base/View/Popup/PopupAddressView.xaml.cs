namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupAddressView.xaml
    /// </summary>
    public partial class PopupAddressView : BaseCore {
        public PopupAddressView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupAddress(null);
            InitializeComponent();
        }

        public PopupAddressView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupAddress(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAddress(null);
        }
    }
}
