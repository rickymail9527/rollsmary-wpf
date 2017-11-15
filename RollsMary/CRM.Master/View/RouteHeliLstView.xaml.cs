using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class RouteHeliLstView : BaseCore
    {
        public RouteHeliLstView()
        {
            this.DataContext = ViewModelLocator.RouteHeliLstViewMain(null);
            InitializeComponent();
        }

        public RouteHeliLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.RouteHeliLstViewMain(pKey);
            InitializeComponent();
        }


    }
}
