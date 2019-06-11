using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ServiceCounterLogBookDtlView.xaml
    /// </summary>
    public partial class ServiceCounterLogBookDtlView : BaseCore {
        public ServiceCounterLogBookDtlView() {
            this.DataContext = ViewModelLocator.ServiceCounterLogBookDtlViewModelMain(null);
            InitializeComponent();
        }

        public ServiceCounterLogBookDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ServiceCounterLogBookDtlViewModelMain(pKey);
            InitializeComponent();
        }
    }
}
