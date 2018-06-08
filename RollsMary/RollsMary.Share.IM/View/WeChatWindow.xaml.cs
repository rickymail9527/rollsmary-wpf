using RollsMary.Share.IM.ViewModel;
using System.Windows;

namespace RollsMary.Share.IM.View {
    /// <summary>
    /// Interaction logic for WeChatWindow.xaml
    /// </summary>
    public partial class WeChatWindow : Window {
        public WeChatWindow() {
            this.DataContext = new WeChatWindowViewModel();

            InitializeComponent();
        }
    }
}
