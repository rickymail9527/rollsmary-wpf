using CRM.Share.ViewModel;
using RollsMary.Base.View;

namespace CRM.Share.View {

    /// <summary>
    /// Interaction logic for TaskSheetDtlView.xaml
    /// </summary>
    public partial class TaskSheetDtlView : BaseCore {

        public TaskSheetDtlView() {
            this.DataContext = ViewModelLocator.TaskSheetDtlViewMain(null);
            InitializeComponent();
        }

        public TaskSheetDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.TaskSheetDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}