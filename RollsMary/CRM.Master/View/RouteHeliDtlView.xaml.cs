using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class RouteHeliDtlView : BaseCore
    {
        public RouteHeliDtlView()
        {
            this.DataContext = ViewModelLocator.RouteHeliDtlViewMain(null);
            InitializeComponent();
        }

        public RouteHeliDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.RouteHeliDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
