using RollsMary.Base.View;
namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Interaction logic for Page1.xaml
    /// </summary>
    public partial class SUNERPCefCreditTeamView : BaseCore {
        public SUNERPCefCreditTeamView() {
            this.DataContext = ViewModel.ViewModelLocator.SUNERPCefCreditTeam(null);
            InitializeComponent();
        }

        public SUNERPCefCreditTeamView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.SUNERPCefCreditTeam(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}
