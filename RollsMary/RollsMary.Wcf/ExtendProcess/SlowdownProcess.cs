using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.Configuration;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using Newtonsoft.Json;
using NLog;
using RollsMary.Data.Infos.UpdateClient;
using RollsMary.Wcf.Helpers;

namespace RollsMary.Wcf.ExtendProcess {
    public class SlowdownProcess : ISlowdownProcess {
        private readonly NameValueCollection _appSettings;
        private readonly ConnectionStringSettingsCollection _connStrings;
        private const int period = 3;
        private readonly string ProcessToken;
        private readonly string SerialNumber;
        private readonly ICollection<int> waitSecondTimes;
        private readonly ICollection<string> blockURIs;
        private readonly DateTimeOffset DBSysDate;
        private readonly ProcessTokenHelper tokenHelper;
        private static int RemainDays;
        public SlowdownProcess() {
            waitSecondTimes = new Collection<int> { 0, 3, 7, 11, 16, 30 };
            blockURIs = new Collection<string> { "GetCheckActionAuthority", "GetAgentRemarkHistoryList" };
            tokenHelper = new ProcessTokenHelper();
            var info = new UpdateClientInfo();
            string pMsg = string.Empty;
            var result = info.GetProcessToken(ref pMsg);
            ProcessToken = result.ProcssToken;
            DBSysDate = result.DBSysDateTime.ToUniversalTime();
        }
        public SlowdownProcess(NameValueCollection appSettings, ConnectionStringSettingsCollection connetionStrings) {
            _appSettings = appSettings ?? throw new ArgumentNullException(nameof(appSettings));
            _connStrings = connetionStrings ?? throw new ArgumentNullException(nameof(connetionStrings));
            ProcessToken = _appSettings[nameof(ProcessToken)] ?? throw new ArgumentNullException(nameof(ProcessToken));
            SerialNumber = _appSettings[nameof(SerialNumber)] ?? throw new ArgumentNullException(nameof(SerialNumber));
            waitSecondTimes = new Collection<int> { 0, 3, 7, 11, 16, 30 };
            blockURIs = new Collection<string> { "GetCheckActionAuthority", "GetAgentRemarkHistoryList" };
            tokenHelper = new ProcessTokenHelper();
        }
        public async Task ProcessAsync(string requestURI = "") {
            var payload = tokenHelper.DecrypteToken(ProcessToken);
            var remainDays = CalRemainDays(payload);
            if (remainDays < 0) {
                var index = 1 + Math.Abs(remainDays) / period;
                var delaySeconds = waitSecondTimes.ElementAtOrDefault(index);
                var actionSegment = requestURI.Split('/').LastOrDefault<string>();
                var isExists = blockURIs.Any(u => u.Contains(actionSegment));
                if (isExists) {
                    var ts = TimeSpan.FromSeconds(delaySeconds);
                    await Task.Delay(ts);
                }
            }
            await LogProcessAsync(payload);
        }

        private async Task LogProcessAsync(PayloadData payload = null) {
            LogEventInfo theEvent = new LogEventInfo(LogLevel.Trace, "", "");
            theEvent.Properties["operationName"] = "SlowDownProcess";
            theEvent.Properties["queryParms"] = JsonConvert.SerializeObject(payload);
            Logger _log = LogManager.GetLogger("requestLogger");
            _log.Log(theEvent);
            await Task.CompletedTask;
        }

        private int CalRemainDays(PayloadData payload) {
            //var startDate = DateTimeOffset.Parse(payload["StartDate"].ToString());
            //var dueDate = DateTimeOffset.Parse(payload["DueDate"].ToString());
            var expireDate = DateTimeOffset.FromUnixTimeSeconds(payload.exp).ToUniversalTime();
            var currentDate = DateTimeOffset.UtcNow.ToUniversalTime();
            int remainDays;
            if (currentDate.CompareTo(DBSysDate) < 0) {
                remainDays = -10;
            }
            else if (currentDate.CompareTo(expireDate) > 0) {
                remainDays = currentDate.Subtract(expireDate).Days;
                remainDays = remainDays == 0 ? -1 : remainDays;
            }
            else {
                remainDays = expireDate.Subtract(currentDate).Days;
            }
            RemainDays = remainDays;
            return remainDays;
        }
    }
}
