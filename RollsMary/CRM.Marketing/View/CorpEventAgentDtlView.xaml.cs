using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for CorpEventAgentDtlView.xaml
    /// </summary>
    public partial class CorpEventAgentDtlView : BaseCore {
        public CorpEventAgentDtlView() {
            this.DataContext = ViewModelLocator.CorpEventAgentDtlViewMain(null);
            InitializeComponent();
        }

        public CorpEventAgentDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.CorpEventAgentDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
