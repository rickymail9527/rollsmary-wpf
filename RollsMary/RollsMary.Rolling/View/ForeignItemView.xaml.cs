using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for ForeignItem.xaml
    /// </summary>
    public partial class ForeignItemView : BaseCore {
        public ForeignItemView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.ForeignItem(null);
            InitializeComponent();
        }

        public ForeignItemView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.ForeignItem(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignItem(null);
        }
    }
}
