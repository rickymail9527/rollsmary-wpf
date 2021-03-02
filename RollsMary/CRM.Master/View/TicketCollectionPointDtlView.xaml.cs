using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class TicketCollectionPointDtlView : BaseCore
    {
        public TicketCollectionPointDtlView()
        {
            this.DataContext = ViewModelLocator.TicketCollectionPointDtlViewMain(null);
            InitializeComponent();
        }

        public TicketCollectionPointDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.TicketCollectionPointDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
