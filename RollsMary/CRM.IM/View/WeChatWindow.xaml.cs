using CRM.IM.ViewModel;
using System.Windows;

namespace CRM.IM.View {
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
