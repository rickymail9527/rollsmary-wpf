using RollsMary.Base.View;
using RollsMary.Others.ViewModel;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for OfflineOALstView.xaml
    /// </summary>
    public partial class OfflineOALstView : BaseCore {
        public OfflineOALstView() {
            this.DataContext = ViewModelLocator.OfflineOALst(null);
            InitializeComponent();
        }

        public OfflineOALstView(string pKey = null) {
            this.DataContext = ViewModelLocator.OfflineOALst(pKey);
            InitializeComponent();
        }
    }
}