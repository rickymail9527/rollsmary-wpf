using RollsMary.Base.View;
using CRM.Agent.ViewModel;

namespace CRM.Agent.View {
    /// <summary>
    /// Interaction logic for BookingShowTicketLstView.xaml
    /// </summary>
    public partial class AccountRelationshipsAnalysisLstView : BaseCore {
        public AccountRelationshipsAnalysisLstView() {
            this.DataContext = ViewModelLocator.AccountRelationshipsAnalysisLstViewMain(null);
            InitializeComponent();
        }
        public AccountRelationshipsAnalysisLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.AccountRelationshipsAnalysisLstViewMain(null);
            InitializeComponent();
        }
    }
}
