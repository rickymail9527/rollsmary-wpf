using RollsMary.Base.View;
using RollsMary.Marketing.ViewModel;

namespace RollsMary.Marketing.View {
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

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModelLocator.GiftLstViewMain(null);
        }

    }
}
