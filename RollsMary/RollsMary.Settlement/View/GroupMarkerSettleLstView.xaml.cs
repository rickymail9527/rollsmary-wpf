using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for GroupMarkerSettleLstView.xaml
    /// </summary>
    public partial class GroupMarkerSettleLstView : BaseCore {
        public GroupMarkerSettleLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.GroupMarkerSettleLst(null);
            InitializeComponent();
        }

        public GroupMarkerSettleLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.GroupMarkerSettleLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.GroupMarkerSettleLst(null);
        }
    }
}
