using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for ParticipantDtl.xaml
    /// </summary>
    public partial class ContactTranParticipantDtlView : BaseCore {
        public ContactTranParticipantDtlView() {
            this.DataContext = ViewModelLocator.ContactTranParticipantDtlViewMain(null);
            InitializeComponent();
        }

        public ContactTranParticipantDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ContactTranParticipantDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
