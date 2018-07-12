using RollsMary.Base.View;
using RollsMary.Master.ViewModel;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class TeamMemberLstView : BaseCore {
        public TeamMemberLstView() {
            this.DataContext = ViewModelLocator.TeamMemberLst(null);
            InitializeComponent();
        }

        public TeamMemberLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.TeamMemberLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TeamMemberLst(null);
        }
    }


}
