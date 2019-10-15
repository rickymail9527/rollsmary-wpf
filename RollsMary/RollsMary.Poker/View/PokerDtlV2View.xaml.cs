using RollsMary.Base.View;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Poker.View {
    /// <summary>
    /// 戶口資料 > 戶口列表 > 戶口管理
    /// Interaction logic for AgentDtl.xaml
    /// </summary>
    public partial class PokerDtlV2View : BaseCore {
        public PokerDtlV2View() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerDtlV2(null);
            InitializeComponent();
        }

        public PokerDtlV2View(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerDtlV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerDtlV2(null);
        }

        private void Button_MouseRightButtonUp(object sender, MouseButtonEventArgs e) {
            e.Handled = true;
        }

        private void Button_MouseLeftButtonDown(object sender, MouseButtonEventArgs e) {
            var button = sender as Button;
            if (button != null) {
                button.ContextMenu.DataContext = button.DataContext;
                button.ContextMenu.IsOpen = true;
            }
        }
    }
}
