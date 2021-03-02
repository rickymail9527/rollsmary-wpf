using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class CasinoCardDtlView : BaseCore {
        public CasinoCardDtlView() {
            this.DataContext = ViewModelLocator.CasinoCardDtlViewMain(null);
            InitializeComponent();
        }

        public CasinoCardDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.CasinoCardDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
