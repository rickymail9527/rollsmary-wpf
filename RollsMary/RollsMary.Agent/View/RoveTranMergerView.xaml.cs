using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for RoveTranMergerView.xaml
    /// </summary>
    public partial class RoveTranMergerView : BaseCore {

        public RoveTranMergerView() {
            this.DataContext = ViewModel.ViewModelLocator.RoveTranMerger(null);
            InitializeComponent();
        }

        public RoveTranMergerView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.RoveTranMerger(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RoveTranMerger(null);
        }
    }
}
