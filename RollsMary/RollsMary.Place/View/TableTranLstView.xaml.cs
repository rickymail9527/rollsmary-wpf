using RollsMary.Base.View;

namespace RollsMary.Place.View {

    /// <summary>
    /// Interaction logic for TableTranLst.xaml
    /// </summary>
    public partial class TableTranLstView : BaseCore {

        public TableTranLstView() {
            this.DataContext = ViewModel.ViewModelLocator.TableTranLst(null);
            InitializeComponent();
        }

        public TableTranLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.TableTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TableTranLst(null);
        }
    }
}