using RollsMary.Base.View;

namespace RollsMary.Place.View {

    /// <summary>
    /// Interaction logic for LookupCustomer.xaml
    /// </summary>
    public partial class LookupCustomerView : BaseCore {

        public LookupCustomerView() {
            this.DataContext = ViewModel.ViewModelLocator.LookupCustomer(null);
            InitializeComponent();
        }

        public LookupCustomerView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.LookupCustomer(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.LookupCustomer(null);
        }
    }
}