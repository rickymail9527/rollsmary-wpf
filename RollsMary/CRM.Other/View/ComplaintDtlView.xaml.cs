using CRM.Other.ViewModel;
using RollsMary.Base.View;

namespace CRM.Other.View {
    /// <summary>
    /// Interaction logic for Complaint Detail
    /// </summary>
    public partial class ComplaintDtlView : BaseCore {
        public ComplaintDtlView() {
            this.DataContext = ViewModelLocator.ComplaintDtlViewMain(null);
            InitializeComponent();
        }

        public ComplaintDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ComplaintDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
