using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Navigation;
using System.Windows.Shapes;

namespace TestEntrustCardPrinterWPF {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class MainWindow : Window {
        public MainWindow() {
            InitializeComponent();
        }

        private void Button_Click(object sender, RoutedEventArgs e) {
            using (var _ecpProcess = new EntructCardPrinterProcess()) {
                try {
                    _ecpProcess.ActionEmboss(new CardPrinterOptions() {
                        PrinterName = "XPS Card Printer",
                        AgentCode = "001-9999",
                        AgentName = "I AM YOUR FATHER",
                        CardNumber = "1234 5678 9999 9999",
                    });
                } catch (Exception _ex) {
                    Console.WriteLine($"Exception during embossing: {_ex.Message}");
                }
            }
        }
    }
}
