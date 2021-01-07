using CRM.Other.ViewModel;
using RollsMary.Base.View;

namespace CRM.Other.View {
    /// <summary>
    /// Interaction logic for CorpEventGuestDtlView.xaml
    /// </summary>
    public partial class ComplaintFollowDtlView : BaseCore {
        public ComplaintFollowDtlView() {
            this.DataContext = ViewModelLocator.ComplaintFollowDtlViewMain(null);
            InitializeComponent();
        }
        public ComplaintFollowDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ComplaintFollowDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
