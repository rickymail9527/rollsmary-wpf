using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ShiftHandoverLstView.xaml
    /// </summary>
    public partial class EventCodeLstView : BaseCore {
        public EventCodeLstView() {
            this.DataContext = ViewModelLocator.EventCodeLstViewModelMain(null);
            InitializeComponent();
        }

        public EventCodeLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.EventCodeLstViewModelMain(null);
            InitializeComponent();
        }
    }

}
