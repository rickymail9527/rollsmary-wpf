using RollsMary.Base.View;
using RollsMary.Master.ViewModel;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for TeamMemberByUsrDtlView.xaml
    /// </summary>
    public partial class TeamMemberByUsrDtlView : BaseCore {
        public TeamMemberByUsrDtlView() {
            this.DataContext = ViewModelLocator.TeamMemberByUsrDtl(null);
            InitializeComponent();
        }
        public TeamMemberByUsrDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.TeamMemberByUsrDtl(null);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TeamMemberByUsrDtl(null);
        }
    }
}
