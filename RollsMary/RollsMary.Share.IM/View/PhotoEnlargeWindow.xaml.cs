using RollsMary.Share.IM.ViewModel;
using System.Windows;

namespace RollsMary.Share.IM.View {
    /// <summary>
    /// Interaction logic for PhotoEnlargeWindow.xaml
    /// </summary>
    public partial class PhotoEnlargeWindow : Window {
        public PhotoEnlargeWindow() {
            this.DataContext = new PhotoEnlargeWindowViewModel();
            InitializeComponent();
        }
    }
}
