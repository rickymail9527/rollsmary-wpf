using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for RouteTicketDtlView.xaml
    /// </summary>
    public partial class RouteTicketDtlView : BaseCore
    {
        public RouteTicketDtlView()
        {
            this.DataContext = ViewModelLocator.RouteTicketDtlViewMain(null);
            InitializeComponent();
        }

        public RouteTicketDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.RouteTicketDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
