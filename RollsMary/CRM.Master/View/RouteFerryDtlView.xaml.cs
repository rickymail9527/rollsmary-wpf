using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class RouteFerryDtlView : BaseCore
    {
        public RouteFerryDtlView()
        {
            this.DataContext = ViewModelLocator.RouteFerryDtlViewMain(null);
            InitializeComponent();
        }

        public RouteFerryDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.RouteFerryDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
