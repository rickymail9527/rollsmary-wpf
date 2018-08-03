using CRM.Agent.ViewModel;
using RollsMary.Base.View;

namespace CRM.Agent.View {
    /// <summary>
    /// Interaction logic for BookingShowTicketLstView.xaml
    /// </summary>
    public partial class AccountRelationshipsAnalysisDtlView : BaseCore {
        public AccountRelationshipsAnalysisDtlView() {
            this.DataContext = ViewModelLocator.AccountRelationshipsAnalysisDtlViewMain(null);
            InitializeComponent();
        }
        public AccountRelationshipsAnalysisDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.AccountRelationshipsAnalysisDtlViewMain(null);
            InitializeComponent();
        }
    }
}
