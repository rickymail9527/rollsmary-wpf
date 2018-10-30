using RollsMary.Agent.ViewModel;
using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for TeamMemberDtlView.xaml
    /// </summary>
    public partial class RoveDtlView : BaseCore {
        public RoveDtlView() {
            this.DataContext = ViewModelLocator.RoveDtlViewMain(null);
            InitializeComponent();
        }
        public RoveDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoveDtlViewMain(null);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RoveDtlViewMain(null);
        }
    }
}
