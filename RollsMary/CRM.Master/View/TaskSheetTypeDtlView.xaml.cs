using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for TaskSheetTypeDtlView.xaml
    /// </summary>
    public partial class TaskSheetTypeDtlView : BaseCore {
        public TaskSheetTypeDtlView() {
            this.DataContext = ViewModelLocator.TaskSheetTypeDtlViewMain(null);
            InitializeComponent();
        }

        public TaskSheetTypeDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.TaskSheetTypeDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
