using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for GiftLstView.xaml
    /// </summary>
    public partial class GiftLstView : BaseCore {
        public GiftLstView() {
            this.DataContext = ViewModelLocator.GiftLstViewMain(null);
            InitializeComponent();
        }

        public GiftLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.GiftLstViewMain(pKey);
            InitializeComponent();
        }
    }
}
