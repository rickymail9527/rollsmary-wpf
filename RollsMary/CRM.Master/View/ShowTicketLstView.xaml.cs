using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ShowTicketSettings.xaml
    /// </summary>
    public partial class ShowTicketLstView : BaseCore
    {
        public ShowTicketLstView()
        {
            this.DataContext = ViewModelLocator.ShowTicketLstViewModelMain(null);
            InitializeComponent();
        }

        public ShowTicketLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.ShowTicketLstViewModelMain(null);
            InitializeComponent();
        }
    }
}
