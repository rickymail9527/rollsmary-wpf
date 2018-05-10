namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupCustomerRemarkView.xaml
    /// </summary>
    public partial class PopupCustomerRemarkView : BaseCore {
        public PopupCustomerRemarkView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupCustomerRemark(null);
            InitializeComponent();
        }
        public PopupCustomerRemarkView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupCustomerRemark(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupCustomerRemark(null);
        }
    }
}
