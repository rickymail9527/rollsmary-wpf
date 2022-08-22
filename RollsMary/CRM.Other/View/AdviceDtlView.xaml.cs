using CRM.Other.ViewModel;
using RollsMary.Base.View;

namespace CRM.Other.View {
    /// <summary>
    /// Interaction logic for Advice Detail
    /// </summary>
    public partial class AdviceDtlView : BaseCore {
        public AdviceDtlView() {
            this.DataContext = ViewModelLocator.AdviceDtlViewMain(null);
            InitializeComponent();
        }

        public AdviceDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.AdviceDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
