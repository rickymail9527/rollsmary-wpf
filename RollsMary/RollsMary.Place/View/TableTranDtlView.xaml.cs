using RollsMary.Base.View;

namespace RollsMary.Place.View {

    /// <summary>
    /// Interaction logic for TableTranDtlView.xaml
    /// </summary>
    public partial class TableTranDtlView : BaseCore {

        public TableTranDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.TableTranDtl(null);
            InitializeComponent();
        }

        public TableTranDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.TableTranDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TableTranDtl(null);
        }
    }
}