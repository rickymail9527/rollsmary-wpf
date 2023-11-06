using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for GroupMarkerSetLstView.xaml
    /// </summary>
    public partial class GroupMarkerSetLstView : BaseCore {
        public GroupMarkerSetLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.GroupMarkerSet(null);
            InitializeComponent();
        }

        public GroupMarkerSetLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.GroupMarkerSet(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.GroupMarkerSet(null);
        }
    }
}
