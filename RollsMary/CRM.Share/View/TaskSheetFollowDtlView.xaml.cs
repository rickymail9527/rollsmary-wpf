using CRM.Share.ViewModel;
using RollsMary.Base.View;


namespace CRM.Share.View {
    /// <summary>
    /// Interaction logic for TaskSheetFollowDtlView.xaml
    /// </summary>
    public partial class TaskSheetFollowDtlView : BaseCore {
        public TaskSheetFollowDtlView() {
            this.DataContext = ViewModelLocator.TaskSheetFollowDtlViewMain(null);
            InitializeComponent();
        }

        public TaskSheetFollowDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.TaskSheetFollowDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
