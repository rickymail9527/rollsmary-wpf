using RollsMary.Base.View;
using RollsMary.Master.ViewModel;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for TeamMemberDtlView.xaml
    /// </summary>
    public partial class TeamMemberDtlView : BaseCore {
        public TeamMemberDtlView() {
            this.DataContext = ViewModelLocator.TeamMemberDtl(null);
            InitializeComponent();
        }
        public TeamMemberDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.TeamMemberDtl(null);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TeamMemberDtl(null);
        }
    }
}
