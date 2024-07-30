using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class GolfCourseLstView : BaseCore
    {
        public GolfCourseLstView()
        {
            this.DataContext = ViewModelLocator.GolfCourseLstViewMain(null);
            InitializeComponent();
        }

        public GolfCourseLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.GolfCourseLstViewMain(pKey);
            InitializeComponent();
        }
        
    }
}
