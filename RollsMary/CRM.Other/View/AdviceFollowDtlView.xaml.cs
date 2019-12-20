using CRM.Other.ViewModel;
using RollsMary.Base.View;

namespace CRM.Other.View {
    /// <summary>
    /// Interaction logic for AdviceFollowDtlView.xaml
    /// </summary>
    public partial class AdviceFollowDtlView : BaseCore {
        public AdviceFollowDtlView() : this(null) {
            InitializeComponent();
        }

        public AdviceFollowDtlView(string pKey) {
            this.DataContext = ViewModelLocator.AdviceFollowDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
