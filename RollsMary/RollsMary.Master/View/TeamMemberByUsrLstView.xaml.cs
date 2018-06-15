using RollsMary.Base.View;
using RollsMary.Master.ViewModel;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class TeamMemberByUsrLstView : BaseCore {
        public TeamMemberByUsrLstView() {
            this.DataContext = ViewModelLocator.TeamMemberByUsrLst(null);
            InitializeComponent();
        }

        public TeamMemberByUsrLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.TeamMemberByUsrLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TeamMemberByUsrLst(null);
        }
    }


}
