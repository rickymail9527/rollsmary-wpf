using RollsMary.Base.View;
namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for Page1.xaml
    /// </summary>
    public partial class CefTableFollowManagementView : BaseCore {
        public CefTableFollowManagementView() {
            this.DataContext = ViewModel.ViewModelLocator.CefTableFollowManagement(null);
            InitializeComponent();
        }

        public CefTableFollowManagementView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.CefTableFollowManagement(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}
