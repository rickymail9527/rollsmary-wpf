using CRM.Master.ViewModel;
using RollsMary.Base.View;
namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for EventCodeDtlViewModelMain.xaml
    /// </summary>
    public partial class EventCodeDtlView : BaseCore {
        public EventCodeDtlView() {
            this.DataContext = ViewModelLocator.EventCodeDtlViewModelMain(null);
            InitializeComponent();
        }
        public EventCodeDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.EventCodeDtlViewModelMain(null);
            InitializeComponent();
        }
    }

}
