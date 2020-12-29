using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for EventLstViewModelMain.xaml
    /// </summary>
    public partial class EventLstView : BaseCore {
        public EventLstView() {
            this.DataContext = ViewModelLocator.EventLstViewModelMain(null);
            InitializeComponent();
        }

        public EventLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.EventLstViewModelMain(null);
            InitializeComponent();
        }
    }

}
