using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class PreferenceTypeDtlView : BaseCore {
        public PreferenceTypeDtlView() {
            this.DataContext = ViewModelLocator.PreferenceTypeDtlViewMain(null);
            InitializeComponent();
        }

        public PreferenceTypeDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.RelationShipDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
