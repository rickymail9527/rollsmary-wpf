using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class DepartmentTeamLstView : BaseCore
    {
        public DepartmentTeamLstView()
        {
            this.DataContext = ViewModelLocator.DepartmentTeamLstViewMain(null);
            InitializeComponent();
        }

        public DepartmentTeamLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.DepartmentTeamLstViewMain(pKey);
            InitializeComponent();
        }


    }
}
