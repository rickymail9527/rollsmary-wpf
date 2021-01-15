using RollsMary.Base.View;
using RollsMary.Place.ViewModel;

namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for TableTranView.xaml
    /// </summary>
    public partial class TableTranView : BaseCore {
        public TableTranView() {
            this.DataContext = ViewModelLocator.TableTran(null);
            InitializeComponent();
        }

        public TableTranView(string pKey) {
            this.DataContext = ViewModelLocator.TableTran(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TableTran(null);
        }
    }
}
