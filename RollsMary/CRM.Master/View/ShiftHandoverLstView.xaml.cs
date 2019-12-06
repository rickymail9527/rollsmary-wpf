using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for ShiftHandoverLstView.xaml
    /// </summary>
    public partial class ShiftHandoverLstView : BaseCore {
        public ShiftHandoverLstView() {
            this.DataContext = ViewModelLocator.ShiftHandoverLstViewModelMain(null);
            InitializeComponent();
        }

        public ShiftHandoverLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.ShiftHandoverLstViewModelMain(null);
            InitializeComponent();
        }
    }
    
}
