using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Monitor.Helpers {
    public class MonitorUtil {
        public static string GetWcfPointAddress() {
            try {
                ExeConfigurationFileMap configMap = new ExeConfigurationFileMap();
                configMap.ExeConfigFilename = AppDomain.CurrentDomain.BaseDirectory + "/RollsMary.Core.exe.config";
                Configuration _config = ConfigurationManager.OpenMappedExeConfiguration(configMap, ConfigurationUserLevel.None);
                string _address = _config.AppSettings.Settings["EndPointAddress"].Value;
                return _address;
            }
            catch (Exception _ex) {
                return string.Empty;
            }
        }

        public static string GetMonitorPipeName() {
            string _pipeName = "monitor" + GetWcfKey();
            return _pipeName;
        }

        public static string GetRollsmaryPipName() {
            string _pipeName = "rollsmary" + GetWcfKey();
            return _pipeName;
        }
        public static string GetWcfKey() {
            string _wcfName = GetWcfPointAddress();
            try {
                _wcfName = _wcfName ?? "";
                _wcfName = _wcfName.Replace("/", "_").Replace(":", "").Replace(".", "").ToLower();
                return _wcfName;
            }
            catch (Exception _ex) {
                return _wcfName;
            }
        }
    }
}
