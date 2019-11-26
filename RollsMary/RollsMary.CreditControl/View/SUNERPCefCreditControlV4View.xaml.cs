using RollsMary.Base.View;
namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Interaction logic for Page1.xaml
    /// </summary>
    public partial class SUNERPCefCreditControlV4View : BaseCore {
        public SUNERPCefCreditControlV4View() {
            this.DataContext = ViewModel.ViewModelLocator.SUNERPCefCreditControlV4(null);
            InitializeComponent();
        }

        public SUNERPCefCreditControlV4View(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.SUNERPCefCreditControlV4(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}
