using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for ContactTranUsrDtlView.xaml
    /// </summary>
    public partial class ContactTranUsrDtlView : BaseCore {
        public ContactTranUsrDtlView() {
            this.DataContext = ViewModelLocator.ContactTranUsrDtlViewMain(null);
            InitializeComponent();
        }

        public ContactTranUsrDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ContactTranUsrDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
