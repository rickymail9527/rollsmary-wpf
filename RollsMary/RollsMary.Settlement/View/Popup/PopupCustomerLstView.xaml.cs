using RollsMary.Base.View;

namespace RollsMary.Settlement.View.Popup {
    /// <summary>
    /// Interaction logic for PopupCustomerLstView.xaml
    /// </summary>
    public partial class PopupCustomerLstView : BaseCore {
        public PopupCustomerLstView() {
            this.DataContext = ViewModel.ViewModelLocator.PopCustomerLst(null);
            InitializeComponent();
        }

        public PopupCustomerLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopCustomerLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopCustomerLst(null);
        }
    }
}
