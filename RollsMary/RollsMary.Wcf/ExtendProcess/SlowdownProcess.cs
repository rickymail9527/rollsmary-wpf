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
using RollsMary.Wcf.Helpers;

namespace RollsMary.Wcf.ExtendProcess {
    public class SlowdownProcess : ISlowdownProcess {
        private readonly NameValueCollection _appSettings;
        private readonly ConnectionStringSettingsCollection _connStrings;
        private const string issuer = "PNB Auth";
        private const int period = 3;
        private readonly string ProcessToken;
        private readonly string SerialNumber;
        private readonly ICollection<int> waitSecondTimes;
        private readonly int expireDays;
        private readonly ICollection<string> blockURIs;
        private readonly DateTimeOffset dbTime;
        private readonly ProcessTokenHelper tokenHelper;
        public SlowdownProcess(NameValueCollection appSettings, ConnectionStringSettingsCollection connetionStrings) {
            _appSettings = appSettings ?? throw new ArgumentNullException(nameof(appSettings));
            _connStrings = connetionStrings ?? throw new ArgumentNullException(nameof(connetionStrings));
            ProcessToken = _appSettings[nameof(ProcessToken)] ?? throw new ArgumentNullException(nameof(ProcessToken));
            SerialNumber = _appSettings[nameof(SerialNumber)] ?? throw new ArgumentNullException(nameof(SerialNumber));
            waitSecondTimes = new Collection<int> { 0, 3, 7, 11, 16, 30 };
            expireDays = 3;
            blockURIs = new Collection<string> { "GetCheckActionAuthority", "GetAgentRemarkHistoryList" };
            tokenHelper = new ProcessTokenHelper();
        }
        public async Task ProcessAsync(string requestURI = "") {
            var payload = await tokenHelper.DecrypteToken(ProcessToken);
            var remainDays = GetRemainDays(payload);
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

        private async Task LogProcessAsync(IDictionary<string, object> payload = null) {
            LogEventInfo theEvent = new LogEventInfo(LogLevel.Trace, "", "");
            theEvent.Properties["operationName"] = "SlowDownProcess";
            theEvent.Properties["queryParms"] = JsonConvert.SerializeObject(payload);
            Logger _log = LogManager.GetLogger("requestLogger");
            _log.Log(theEvent);
            await Task.CompletedTask;
        }

        private int GetRemainDays(IDictionary<string, object> payload) {
            var startDate = DateTimeOffset.Parse(payload["StartDate"].ToString()).UtcDateTime;
            var dueDate = DateTimeOffset.Parse(payload["DueDate"].ToString()).UtcDateTime;
            var currentDate = DateTimeOffset.UtcNow.DateTime;
            int remainDays;
            if (currentDate.CompareTo(startDate) < 0) {
                remainDays = -10;
            }
            else if (currentDate.CompareTo(dueDate) > 0) {
                remainDays = currentDate.Subtract(dueDate).Days;
                remainDays = remainDays == 0 ? -1 : remainDays;
            }
            else {
                remainDays = dueDate.Subtract(currentDate).Days;
            }
            return remainDays;
        }
    }
}
