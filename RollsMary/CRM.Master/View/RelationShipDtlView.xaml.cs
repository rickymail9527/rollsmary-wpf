using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class RelationShipDtlView : BaseCore {
        public RelationShipDtlView() {
            this.DataContext = ViewModelLocator.RelationShipDtlViewMain(null);
            InitializeComponent();
        }

        public RelationShipDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.RelationShipDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
