using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.Configuration;
using System.Data;
using System.Linq;
using System.Threading;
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
        private readonly ILogger _log = LogManager.GetLogger("requestLogger");
        public SlowdownProcess() {
            waitSecondTimes = new Collection<int> { 0, 3, 8 };
            blockURIs = new Collection<string> { "GetCheckActionAuthority", "GetAgentByAgentCodeUC", "SetUserEnquiryLog" };
            tokenHelper = new ProcessTokenHelper();
            var info = new UpdateClientInfo();
            string pMsg = string.Empty;
            var result = info.GetProcessToken(ref pMsg);
            ProcessToken = result.ProcessToken;
            DBSysDate = result.DBSysDateTime.ToUniversalTime();
        }
        public SlowdownProcess(NameValueCollection appSettings, ConnectionStringSettingsCollection connetionStrings) {
            _appSettings = appSettings ?? throw new ArgumentNullException(nameof(appSettings));
            _connStrings = connetionStrings ?? throw new ArgumentNullException(nameof(connetionStrings));
            ProcessToken = _appSettings[nameof(ProcessToken)] ?? throw new ArgumentNullException(nameof(ProcessToken));
            SerialNumber = _appSettings[nameof(SerialNumber)] ?? throw new ArgumentNullException(nameof(SerialNumber));
            waitSecondTimes = new Collection<int> { 0, 3, 8 };
            blockURIs = new Collection<string> { "GetCheckActionAuthority", "GetAgentByAgentCodeUC", "SetUserEnquiryLog" };
            tokenHelper = new ProcessTokenHelper();
        }
        public Task ProcessAsync(string requestURI = "") {
            var payload = tokenHelper.DecrypteToken(ProcessToken, true);
            LogEventInfo theEvent = new LogEventInfo(LogLevel.Trace, "", "");
            theEvent.Properties["operationName"] = "SlowDownProcess";
            var waitTime = GetWaitSeconds();
            var actionSegment = requestURI.Split('/').LastOrDefault<string>();
            var isExists = blockURIs.Any(u => actionSegment.Contains(u));
            if (isExists) {
                theEvent.Properties["actionSegment"] = actionSegment;
                theEvent.Properties["delay_time"] = waitTime;
                _log.Log(theEvent);
                Thread.Sleep(waitTime);
            }
            return Task.CompletedTask;
            //await LogProcessAsync(payload);
        }

        private TimeSpan GetWaitSeconds() {
            var payload = tokenHelper.DecrypteToken(ProcessToken, true);
            var waitTime = 0;
            if (payload == null) {
                waitTime = 8;
            }
            else {
                var remainDays = CalRemainDays(payload);
                if (remainDays < 0) {
                    waitTime = Math.Abs(remainDays) / period;
                    waitTime += Math.Abs(remainDays) % period > 0 ? 1 : 0;
                    waitTime = waitTime < 8 ? waitTime : 8;
                }
            }
            var ts = TimeSpan.FromSeconds(waitTime);
            return ts;
        }

        private async Task LogProcessAsync(PayloadData payload = null) {
            LogEventInfo theEvent = new LogEventInfo(LogLevel.Trace, "", "");
            theEvent.Properties["operationName"] = "SlowDownProcess";
            theEvent.Properties["queryParms"] = JsonConvert.SerializeObject(payload);
            _log.Log(theEvent);
            await Task.CompletedTask;
        }

        private int CalRemainDays(PayloadData payload) {
            var expireDate = DateTimeOffset.FromUnixTimeSeconds(payload.exp).ToUniversalTime();
            var currentDate = DateTimeOffset.UtcNow.ToUniversalTime();
            int remainDays;
            if (currentDate.Date.CompareTo(DBSysDate.Date) < 0) {
                remainDays = -10;
            }
            else if (expireDate.CompareTo(currentDate) <= 0) {
                remainDays = expireDate.Subtract(currentDate).Days;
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
