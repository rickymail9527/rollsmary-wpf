using RollsMary.Base.View;
using RollsMary.VIP.ViewModel;

namespace RollsMary.VIP.View {
    /// <summary>
    /// Interaction logic for PersonLstView.xaml
    /// </summary>
    public partial class PersonLstView : BaseCore {
        public PersonLstView() {
            this.DataContext = new PersonLstViewModel();

            InitializeComponent();
        }
    }
}
