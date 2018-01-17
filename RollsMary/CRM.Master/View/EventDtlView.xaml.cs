using CRM.Master.ViewModel;
using RollsMary.Base.View;
namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for EventDtlViewModelMain.xaml
    /// </summary>
    public partial class EventDtlView : BaseCore {
        public EventDtlView() {
            this.DataContext = ViewModelLocator.EventDtlViewModelMain(null);
            InitializeComponent();
        }
        public EventDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.EventDtlViewModelMain(null);
            InitializeComponent();
        }
    }

}
