using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class DepartmentTeamDtlView : BaseCore
    {
        public DepartmentTeamDtlView()
        {
            this.DataContext = ViewModelLocator.DepartmentTeamDtlViewMain(null);
            InitializeComponent();
        }

        public DepartmentTeamDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.DepartmentTeamDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
