using RollsMary.Base.View;
namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Interaction logic for Page1.xaml
    /// </summary>
    public partial class CashLoanControlCefView : BaseCore {
        public CashLoanControlCefView() {
            this.DataContext = ViewModel.ViewModelLocator.CashLoanControl(null);
            InitializeComponent();
        }

        public CashLoanControlCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.CashLoanControl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}
