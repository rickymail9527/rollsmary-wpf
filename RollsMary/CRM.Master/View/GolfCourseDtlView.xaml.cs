using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class GolfCourseDtlView : BaseCore
    {
        public GolfCourseDtlView()
        {
            this.DataContext = ViewModelLocator.GolfCourseDtlViewMain(null);
            InitializeComponent();
        }

        public GolfCourseDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.GolfCourseDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
