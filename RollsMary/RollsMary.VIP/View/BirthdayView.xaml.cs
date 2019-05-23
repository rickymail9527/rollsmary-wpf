using RollsMary.Base.View;
using RollsMary.VIP.ViewModel;

namespace RollsMary.VIP.View {
    /// <summary>
    /// Interaction logic for BirthdayLstView.xaml
    /// </summary>
    public partial class BirthdayView : BaseCore {
        public BirthdayView() {
            this.DataContext = new BirthdayViewModel();

            InitializeComponent();
        }
    }
}
