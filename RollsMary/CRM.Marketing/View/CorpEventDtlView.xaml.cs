using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for CorpEventDtlView.xaml
    /// </summary>
    public partial class CorpEventDtlView : BaseCore {
        public CorpEventDtlView() {
            this.DataContext = ViewModelLocator.CorpEventDtlViewMain(null);
            InitializeComponent();
        }

        public CorpEventDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.CorpEventDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
