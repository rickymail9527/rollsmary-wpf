using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for TaskSheetTypeLstView.xaml
    /// </summary>
    public partial class TaskSheetTypeLstView : BaseCore {
        public TaskSheetTypeLstView() {
            this.DataContext = ViewModelLocator.TaskSheetTypeLstViewMain(null);
            InitializeComponent();
        }

        public TaskSheetTypeLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.TaskSheetTypeLstViewMain(pKey);
            InitializeComponent();
        }
    }
}
