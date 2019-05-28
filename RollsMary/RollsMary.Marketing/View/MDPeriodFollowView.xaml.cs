

using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MDAgentFollowMovementDtlView.xaml
    /// </summary>
    public partial class MDPeriodFollowView : BaseCore {
        public MDPeriodFollowView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDPeriodFollowView(null);
            InitializeComponent();
        }

        public MDPeriodFollowView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDPeriodFollowView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDPeriodFollowView(null);
        }

    }
}

