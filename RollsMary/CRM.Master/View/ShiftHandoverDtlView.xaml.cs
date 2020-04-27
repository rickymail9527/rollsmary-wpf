using CRM.Master.ViewModel;
using RollsMary.Base.View;
namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ShiftHandoverDtlView.xaml
    /// </summary>
    public partial class ShiftHandoverDtlView : BaseCore {     
            public ShiftHandoverDtlView() {
            this.DataContext = ViewModelLocator.ShiftHandoverDtlViewModelMain(null);
            InitializeComponent();
        }
        public ShiftHandoverDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ShowTicketLstViewModelMain(null);
            InitializeComponent();
        }
     }
    
}
