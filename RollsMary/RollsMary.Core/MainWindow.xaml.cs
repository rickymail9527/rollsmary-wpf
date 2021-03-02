using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Core.ViewModel;
using RollsMary.Share.Global;
using System;
using System.Windows;
using System.Windows.Input;
using System.Windows.Interactivity;

//using RollsMary.Core.ViewModel;

namespace RollsMary.Core {

    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class MainWindow : Window {

        /// <summary>
        /// Initializes a new instance of the MainWindow class.
        /// </summary>
        public MainWindow() {
            //Bind MainViewModel here because component will bind viewmodel in views' code behind
            //this.DataContext = ViewModelLocator.Main;
            InitializeComponent();
            this.StateChanged += MainWindow_StateChanged;
           this.LocationChanged += MainWindow_LocationChanged;         

            Messenger.Default.Register<RollsMary.Share.Models.UpdateExportLocationMessage>(this, OnUpdateExportLocationMessage);
        }

        private void OnUpdateExportLocationMessage(RollsMary.Share.Models.UpdateExportLocationMessage pMessage) {
            try {
                Point _location = bgMain.PointToScreen(new Point(0, 0));
                int _locationHeight = 23;
                SysInfo.RollsMaryLocationLeft = (int)_location.X;
                SysInfo.RollsMaryLocationTop = (int)_location.Y - _locationHeight;
                SysInfo.RollsMaryLocationWidth = (int)this.ActualWidth;
                SysInfo.RollsMaryLocationHeight = (int)this.ActualHeight;
            } catch  { }

        }

        private void MainWindow_LocationChanged(object sender, EventArgs e) {
            OnUpdateExportLocationMessage(new Share.Models.UpdateExportLocationMessage());
        }

        private void MainWindow_StateChanged(object sender, EventArgs e) {
            OnUpdateExportLocationMessage(new Share.Models.UpdateExportLocationMessage());
            //if (this.WindowState == WindowState.Minimized) {
            SysInfo.CurrentWindowState = this.WindowState;
            // }
        }

        private DateTime RetrieveLinkerTimestamp() {
            string filePath = System.Reflection.Assembly.GetCallingAssembly().Location;
            const int c_PeHeaderOffset = 60;
            const int c_LinkerTimestampOffset = 8;
            byte[] b = new byte[2048];
            System.IO.Stream s = null;

            try {
                s = new System.IO.FileStream(filePath, System.IO.FileMode.Open, System.IO.FileAccess.Read);
                s.Read(b, 0, 2048);
            } finally {
                if (s != null) {
                    s.Close();
                }
            }

            int i = System.BitConverter.ToInt32(b, c_PeHeaderOffset);
            int secondsSince1970 = System.BitConverter.ToInt32(b, i + c_LinkerTimestampOffset);
            DateTime dt = new DateTime(1970, 1, 1, 0, 0, 0, DateTimeKind.Utc);
            dt = dt.AddSeconds(secondsSince1970);
            dt = dt.ToLocalTime();
            return dt;
        }

        private void Window_Closing(object sender, System.ComponentModel.CancelEventArgs e) {
            Func.SendCloseMonitor();
        }
    }
}