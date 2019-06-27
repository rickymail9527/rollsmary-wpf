using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ServiceCounterRelativeToLogDtlView.xaml
    /// </summary>
    public partial class ServiceCounterRelativeToLogDtlView : BaseCore {
        public ServiceCounterRelativeToLogDtlView() {
            this.DataContext = ViewModelLocator.ServiceCounterRelativeToLogDtlViewModelMain(null);
            InitializeComponent();
        }
        public ServiceCounterRelativeToLogDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ServiceCounterRelativeToLogDtlViewModelMain(pKey);
            InitializeComponent();
        }
    }
}
