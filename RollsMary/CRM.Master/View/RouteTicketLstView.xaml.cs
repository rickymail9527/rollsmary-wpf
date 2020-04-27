using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for RouteTicketLstView.xaml
    /// </summary>
    public partial class RouteTicketLstView : BaseCore
    {
        public RouteTicketLstView()
        {
            this.DataContext = ViewModelLocator.RouteTicketLstViewMain(null);
            InitializeComponent();
        }

        public RouteTicketLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.RouteTicketLstViewMain(pKey);
            InitializeComponent();
        }
    }
}