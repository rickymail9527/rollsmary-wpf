using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for GiftDtlView.xaml
    /// </summary>
    public partial class GiftDtlView : BaseCore {
        public GiftDtlView() {
            this.DataContext = ViewModelLocator.GiftDtlViewMain(null);
            InitializeComponent();
        }

        public GiftDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.GiftDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
