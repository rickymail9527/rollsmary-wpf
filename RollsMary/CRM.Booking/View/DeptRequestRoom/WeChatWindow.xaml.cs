using CRM.Booking.ViewModel.DeptRequestRoom;
using System.Windows;

namespace CRM.Booking.View.DeptRequestRoom {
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
