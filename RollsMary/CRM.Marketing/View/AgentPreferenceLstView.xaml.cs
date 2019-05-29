using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for AgentPreference.xaml
    /// </summary>
    public partial class AgentPreferenceLstView : BaseCore {
        public AgentPreferenceLstView() {
            this.DataContext = ViewModelLocator.AgentPreferenceLstMain(null);
            InitializeComponent();
        }

        public AgentPreferenceLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.AgentPreferenceLstMain(pKey);
            InitializeComponent();
        }
    }
}
