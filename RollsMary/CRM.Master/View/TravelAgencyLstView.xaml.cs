using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class TravelAgencyLstView : BaseCore
    {
        public TravelAgencyLstView()
        {
            this.DataContext = ViewModelLocator.TravelAgencyLstViewMain(null);
            InitializeComponent();
        }

        public TravelAgencyLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.TravelAgencyLstViewMain(pKey);
            InitializeComponent();
        }


    }
}
