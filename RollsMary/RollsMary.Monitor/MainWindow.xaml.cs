using RollsMary.Monitor.ViewModel;
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Pipes;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Forms;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Animation;
using System.Windows.Media.Imaging;
using System.Windows.Navigation;
using System.Windows.Shapes;
using System.Windows.Threading;
using System.Xml;
using System.Xml.Serialization;

namespace RollsMary.Monitor {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class MainWindow : Window {
        public MainWindow() {
            try {              
                this.DataContext = ViewModelLocator.Main;
                InitializeComponent();

            }
            catch (Exception _ex) {

                throw;
            }
        }

        private void Window_Loaded(object sender, RoutedEventArgs e) {
            ////顯示在第二屏幕
            WindowExt.MaximizeToSecondaryMonitor(this);
        }

        private void Window_Closed(object sender, EventArgs e) {
            System.Windows.Application.Current.Shutdown();
        }
    }

}
