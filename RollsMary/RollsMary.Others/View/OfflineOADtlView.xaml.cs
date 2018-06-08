using RollsMary.Base.View;
using RollsMary.Others.ViewModel;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for OfflineOADtlView.xaml
    /// </summary>
    public partial class OfflineOADtlView : BaseCore {
        public OfflineOADtlView() {
            this.DataContext = ViewModelLocator.OfflineOADtl(null);
            InitializeComponent();
        }

        public OfflineOADtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.OfflineOADtl(pKey);
            InitializeComponent();
        }
    }
}
