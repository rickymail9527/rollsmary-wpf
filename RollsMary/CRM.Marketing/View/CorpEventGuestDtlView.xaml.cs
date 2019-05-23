using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for CorpEventGuestDtlView.xaml
    /// </summary>
    public partial class CorpEventGuestDtlView : BaseCore {
        public CorpEventGuestDtlView() {
            this.DataContext = ViewModelLocator.CorpEventGuestDtlViewMain(null);
            InitializeComponent();
        }
        public CorpEventGuestDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.CorpEventGuestDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
