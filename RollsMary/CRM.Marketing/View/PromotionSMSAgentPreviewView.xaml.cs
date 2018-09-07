using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for PromotionSMSAgentPreviewView.xaml
    /// </summary>
    public partial class PromotionSMSAgentPreviewView : BaseCore {
        public PromotionSMSAgentPreviewView() {
            this.DataContext = ViewModelLocator.PromotionSMSAgentPreviewMain(null);
            InitializeComponent();
        }

        public PromotionSMSAgentPreviewView(string pKey = null) {
            this.DataContext = ViewModelLocator.PromotionSMSAgentPreviewMain(pKey);
            InitializeComponent();
        }
    }
}
