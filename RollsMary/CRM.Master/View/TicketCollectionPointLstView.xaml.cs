using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class TicketCollectionPointLstView : BaseCore
    {
        public TicketCollectionPointLstView()
        {
            this.DataContext = ViewModelLocator.TicketCollectionPointLstViewMain(null);
            InitializeComponent();
        }

        public TicketCollectionPointLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.TicketCollectionPointLstViewMain(pKey);
            InitializeComponent();
        }


    }
}
