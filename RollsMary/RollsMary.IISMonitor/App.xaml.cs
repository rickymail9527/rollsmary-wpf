using System.Windows;

namespace RollsMary.IISMonitor {
    /// <summary>
    /// Interaction logic for App.xaml
    /// </summary>
    public partial class App : Application {
        public static string GetWebConfigValue(string pName) {
            string _rtn = string.Empty;
            if (System.Configuration.ConfigurationSettings.AppSettings[pName] != null) {
                _rtn = System.Configuration.ConfigurationSettings.AppSettings[pName].ToString();
            }
            return _rtn;
        }
    }
}
