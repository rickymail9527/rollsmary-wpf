using RollsMary.VIP.ViewModel;
using RollsMary.Base.View;

namespace RollsMary.VIP.View {
    /// <summary>
    /// Interaction logic for PersonDtlView.xaml
    /// </summary>
    public partial class PersonDtlView : BaseCore {
        public PersonDtlView() {
            this.DataContext = new PersonDtlViewModel();

            InitializeComponent();
        }
    }
}
