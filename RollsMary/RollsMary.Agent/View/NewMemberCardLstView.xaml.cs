using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for NewMemberCardLstView.xaml
    /// </summary>
    public partial class NewMemberCardLstView : BaseCore {
        public NewMemberCardLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.NewMemberCardLst(null);
            InitializeComponent();
        }

        public NewMemberCardLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.NewMemberCardLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.NewMemberCardLst(null);
        }
    }
}
