using RollsMary.Base.View;
using RollsMary.Poker.ViewModel;

namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for BirthdayLstView.xaml
    /// </summary>
    public partial class PokerEventView : BaseCore {
        public PokerEventView() {
            this.DataContext = new PokerEventViewModel();

            InitializeComponent();
        }
    }
}
