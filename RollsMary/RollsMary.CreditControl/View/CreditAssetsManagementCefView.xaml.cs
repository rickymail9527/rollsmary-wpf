using RollsMary.Base.View;
namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Interaction logic for Page1.xaml
    /// </summary>
    public partial class CreditAssetsManagementCefView : BaseCore {
        public CreditAssetsManagementCefView() {
            this.DataContext = ViewModel.ViewModelLocator.CreditAssetsManagement(null);
            InitializeComponent();
        }

        public CreditAssetsManagementCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.CreditAssetsManagement(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}
