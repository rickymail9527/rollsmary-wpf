using CefSharp;
using CefSharp.Wpf;
using GalaSoft.MvvmLight.Threading;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.IO;
using System.Linq;
using System.Threading;
using System.Windows;

namespace RollsMary.Core {

    /// <summary>
    /// Interaction logic for App.xaml
    /// </summary>
    public partial class App : Application {
        //Default handle or not
        bool __doHandle = false;
        //public static NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        static App() {
            DispatcherHelper.Initialize();
        }

        public bool DoHandle {
            get { return __doHandle; }
            set { __doHandle = value; }
        }

        private void Application_DispatcherUnhandledException(object sender, System.Windows.Threading.DispatcherUnhandledExceptionEventArgs e) {
            __doHandle = false;

            // Config not auto load when start
            NLog.LogManager.Configuration = new NLog.Config.XmlLoggingConfiguration(SysInfo.ApplicationPath + "NLog.config", true);
            NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
            _Log.Fatal(e.Exception);

            if (System.Diagnostics.Debugger.IsAttached) {
                //You are debugging 
                __doHandle = true;
            }

            //Caught everything
            __doHandle = true;

            if (this.DoHandle) {
                //Handling the exception within the UnhandledException handler.
                MessageBox.Show(e.Exception.Message, "Exception Caught",
                                        MessageBoxButton.OK, MessageBoxImage.Error);
                e.Handled = true;
            } else {
                //If you do not set e.Handled to true, the application will close due to crash.
                MessageBox.Show("Application is going to close! ", "Uncaught Exception");
                e.Handled = false;
            }
        }

        private void Application_Startup(object sender, StartupEventArgs e) {
            AppDomain.CurrentDomain.UnhandledException += new UnhandledExceptionEventHandler(CurrentDomain_UnhandledException);
            //control the dateFormat of datePicker "yyyy-mm-dd"
            Thread.CurrentThread.CurrentCulture = (System.Globalization.CultureInfo)Thread.CurrentThread.CurrentCulture.Clone();
            Thread.CurrentThread.CurrentCulture.DateTimeFormat.ShortDatePattern = RollsMary.Share.Global.Constants.ConstantString.STR_DATE;
            Thread.CurrentThread.CurrentCulture.DateTimeFormat.ShortTimePattern = RollsMary.Share.Global.Constants.ConstantString.STR_DATE_HOURMIN;
            Thread.CurrentThread.CurrentCulture.DateTimeFormat.LongTimePattern = RollsMary.Share.Global.Constants.ConstantString.STR_DATE_HOURMIN;


            if (!Cef.IsInitialized) {
                var settings = new CefSettings { RemoteDebuggingPort = 8088, BrowserSubprocessPath = @"x86\CefSharp.BrowserSubprocess.exe" };
                settings.SetOffScreenRenderingBestPerformanceArgs();
                //settings.CefCommandLineArgs.Add("enable-gpu", "1");
                //settings.CefCommandLineArgs.Add("enable-webgl", "1");
                //settings.CefCommandLineArgs.Add("enable-begin-frame-scheduling", "1");
                //settings.CefCommandLineArgs.Add("--off-screen-frame-rate", "60");
                //settings.CefCommandLineArgs.Add("disable-gpu-vsync", "1");
                //settings.CefCommandLineArgs.Add("disable-gpu", "1");
                Cef.Initialize(settings);
                CefSharpSettings.WcfEnabled = true;
            }
        }


        private void CurrentDomain_UnhandledException(object sender, UnhandledExceptionEventArgs e) {
            Exception ex = e.ExceptionObject as Exception;
            MessageBox.Show(ex.Message, "Uncaught Thread Exception", MessageBoxButton.OK, MessageBoxImage.Error);
        }

        public static string GetSysVersionString() {
            string _startupPath = System.Windows.Forms.Application.StartupPath;
            DateTime _lastUpdateDateTime = DateTime.MinValue;

            string[] _ext = { ".dll", ".exe" };

            if (Directory.Exists(_startupPath)) {
                string[] fileNameList = Directory.GetFiles(_startupPath, "*.*")
                    .Where(f => _ext.Contains(new FileInfo(f).Extension.ToLower()) && (new FileInfo(f).Name.StartsWith("RollsMary") || new FileInfo(f).Name.StartsWith("CRM"))).ToArray();

                for (int i = 0; i < fileNameList.Length; i++) {
                    DateTime _fileLWDateTime = File.GetLastWriteTimeUtc(fileNameList[i]).AddHours(8);
                    if (_fileLWDateTime > _lastUpdateDateTime)
                        _lastUpdateDateTime = _fileLWDateTime;
                }
            }

            return _lastUpdateDateTime.ToString(ConstantString.STR_DATETIME_SYSVERSION);
        }

        public static string GetWebConfigValue(string pName) {
            string _rtn = string.Empty;
            if (System.Configuration.ConfigurationSettings.AppSettings[pName] != null) {
                _rtn = System.Configuration.ConfigurationSettings.AppSettings[pName].ToString();
            }
            return _rtn;
        }
    }
}