using RollsMary.Base.View;

namespace RollsMary.Agent.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class CustomerManagementCefView : BaseCore {

        public CustomerManagementCefView() {
            this.DataContext = ViewModel.ViewModelLocator.CustomerManagementCef(null);
            InitializeComponent();
        }

        public CustomerManagementCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.CustomerManagementCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}