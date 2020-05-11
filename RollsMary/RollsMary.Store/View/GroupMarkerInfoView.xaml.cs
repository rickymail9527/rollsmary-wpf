using RollsMary.Base.View;
using RollsMary.Store.ViewModel;

namespace RollsMary.Store.View {

    /// <summary>
    /// Interaction logic for EditUserInfoView.xaml
    /// </summary>
    public partial class GroupMarkerInfoView : BaseCore {

        public GroupMarkerInfoView() {
            this.DataContext = ViewModelLocator.GroupMarkerInfo(null);
            InitializeComponent();
        }

        public GroupMarkerInfoView(string pKey = null) {
            this.DataContext = ViewModelLocator.GroupMarkerInfo(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.GroupMarkerInfo(null);
        }
    }
}