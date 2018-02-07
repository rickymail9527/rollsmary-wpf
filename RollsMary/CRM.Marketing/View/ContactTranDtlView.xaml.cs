using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for ContactTranDtlView.xaml
    /// </summary>
    public partial class ContactTranDtlView : BaseCore {
        public ContactTranDtlView() {
            this.DataContext = ViewModelLocator.ContactTranDtlViewMain(null);
            InitializeComponent();
        }

        public ContactTranDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ContactTranDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
