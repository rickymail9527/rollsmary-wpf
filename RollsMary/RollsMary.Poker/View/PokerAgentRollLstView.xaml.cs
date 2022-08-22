using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class PokerAgentRollLstView : BaseCore {
        public PokerAgentRollLstView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerAgentRollLstView(null);
            InitializeComponent();
        }

        public PokerAgentRollLstView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerAgentRollLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerAgentRollLstView(null);
        }

        private void TabControl_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e) {

        }

        private void TextBox_TextChanged(object sender, System.Windows.Controls.TextChangedEventArgs e) {

        }

        private void TextBox_TextInput(object sender, System.Windows.Input.TextCompositionEventArgs e) {

        }
    }
}
