using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class AirportLstView : BaseCore
    {
        public AirportLstView()
        {
            this.DataContext = ViewModelLocator.AirportLstViewMain(null);
            InitializeComponent();
        }

        public AirportLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.AirportLstViewMain(pKey);
            InitializeComponent();
        }
        
    }
}
