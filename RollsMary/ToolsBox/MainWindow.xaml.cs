using System.Windows;
using System.Windows.Media;
using System.Windows.Controls;
using ToolsBox.ViewModel;

namespace ToolsBox {

    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class MainWindow : Window {

        /// <summary>
        /// Initializes a new instance of the MainWindow class.
        /// </summary>
        public MainWindow() {
            InitializeComponent();
            Closing += (s, e) => ViewModelLocator.Cleanup();
        }

        private void IC_MouseWheel_Event(object sender, System.Windows.Input.MouseWheelEventArgs e) {
            double ScaleRate = 1.03; 

            var _itemControl = (ItemsControl)sender;
            var _scaleTransform = _itemControl.LayoutTransform as ScaleTransform;

            if (e.Delta > 0) {
                _scaleTransform.ScaleX *= ScaleRate;
                _scaleTransform.ScaleY *= ScaleRate;
            }
            else {
                _scaleTransform.ScaleX /= ScaleRate;
                _scaleTransform.ScaleY /= ScaleRate;
            }
        }
    }
}