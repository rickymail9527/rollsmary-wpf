using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for ContactTranLstView.xaml
    /// </summary>
    public partial class ContactTranLstView : BaseCore {
        public ContactTranLstView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.ContactTranLstViewMain(null);
            InitializeComponent();
        }

        public ContactTranLstView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.ContactTranLstViewMain(pKey);
            InitializeComponent();
        }
    }
}
