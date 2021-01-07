using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class RouteFerryLstView : BaseCore
    {
        public RouteFerryLstView()
        {
            this.DataContext = ViewModelLocator.RouteFerryLstViewMain(null);
            InitializeComponent();
        }

        public RouteFerryLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.RouteFerryLstViewMain(pKey);
            InitializeComponent();
        }


    }
}
