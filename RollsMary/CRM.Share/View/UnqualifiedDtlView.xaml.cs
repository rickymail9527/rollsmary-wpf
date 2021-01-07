using CRM.Share.ViewModel;
using RollsMary.Base.View;

namespace CRM.Share.View {

    /// <summary>
    /// Interaction logic for UnqualifiedDtlView.xaml
    /// </summary>
    public partial class UnqualifiedDtlView : BaseCore {

        public UnqualifiedDtlView() {
            this.DataContext = ViewModelLocator.UnqualifiedDtlViewMain(null);
            InitializeComponent();
        }

        public UnqualifiedDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.UnqualifiedDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}