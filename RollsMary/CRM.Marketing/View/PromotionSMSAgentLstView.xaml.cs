using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for PromotionSMSAgentLstView.xaml
    /// </summary>
    public partial class PromotionSMSAgentLstView : BaseCore {
        public PromotionSMSAgentLstView() {
            this.DataContext = ViewModelLocator.PromotionSMSAgentLstMain(null);
            InitializeComponent();
        }

        public PromotionSMSAgentLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.PromotionSMSAgentLstMain(pKey);
            InitializeComponent();
        }
    }
}
