using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ServiceCounterLogView.xaml
    /// </summary>
    public partial class ServiceCounterLogBookLstView : BaseCore {
        public ServiceCounterLogBookLstView() {
            this.DataContext = ViewModelLocator.ServiceCounterLogBookLstViewModelMain(null);
            InitializeComponent();
        }

        public ServiceCounterLogBookLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.ServiceCounterLogBookLstViewModelMain(null);
            InitializeComponent();
        }
    }
}
