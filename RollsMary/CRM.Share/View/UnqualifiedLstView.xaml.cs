using CRM.Share.ViewModel;
using RollsMary.Base.View;

namespace CRM.Share.View {

    /// <summary>
    /// Interaction logic for UnqualifiedLstView.xaml
    /// </summary>
    public partial class UnqualifiedLstView : BaseCore {

        public UnqualifiedLstView() {
            this.DataContext = ViewModelLocator.UnqualifiedLstViewMain(null);
            InitializeComponent();
        }

        public UnqualifiedLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.UnqualifiedLstViewMain(pKey);
            InitializeComponent();
        }
    }
}