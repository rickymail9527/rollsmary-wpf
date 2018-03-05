using Newtonsoft.Json;
using NLog;
using RollsMary.SignalR.Hubs;
using RollsMary.SignalR.Model;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SignalR.Helper {

    public static class LogUtil {
        private static NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        public static void Log(LogFile pLogFile, string pMsg) {
            try {
                LogType _logType = ChangeFileTypeToLogType(pLogFile);
                //為了方便Check問題，Debug是包含了Info, Warn, Fatal
                if (_logType == LogType.Debug || _logType == LogType.Info || _logType == LogType.Warn || _logType == LogType.Fatal) {
                    _Log.Debug(pMsg);
                }

                switch (_logType) {
                    case LogType.Trace:
                        _Log.Trace(pMsg);
                        break;

                    case LogType.Debug:
                        // _Log.Debug(pMsg);
                        break;

                    case LogType.Info:
                        _Log.Info(pMsg);
                        break;

                    case LogType.Warn:
                        _Log.Warn(pMsg);
                        break;

                    case LogType.Error:
                        _Log.Error(pMsg);
                        break;

                    case LogType.Fatal:
                        _Log.Fatal(pMsg);
                        break;

                    default:
                        _Log.Trace(pMsg);
                        break;
                }
                ConsoleWrite(pMsg);
            } catch (Exception _ex) {
                ConsoleWrite(_ex.Message);
            }
        }

        public static void Log(LogFile pLogFile, Exception pEx, string pExMsg = "") {
            try {
                Log(pLogFile, GetExceptionMsg(pEx) + pExMsg ?? string.Empty);
            } finally { }
        }

        //public static void LogHubConnected(LogFile pLogFile, ConnectedType pConnectedType, string pClientId, List<string> pListGroup, string pMachineName) {
        //    try {
        //        string _group = (pListGroup == null) ? "" : string.Join(",", pListGroup);
        //        string _msg = string.Format("{0}, group={1}, MachineName={2},ClientId={3}", pConnectedType, _group, pMachineName, pClientId);
        //        string _groupMachineList = RollsMaryHub.GetMachineNamesByGroupList(pListGroup);
        //        string _groupMachineListMsg = string.Format("group={0},Connected List:{1}", _group, _groupMachineList);
        //        Log(pLogFile, _msg);
        //        Log(pLogFile, _groupMachineListMsg);
        //    } finally { }
        //}
        public static void LogHubPushUpdateCount(LogFile pLogFile, string pCompID, string pType, int pCount, DateTime pShiftDate, char? pShift) {
            try {
                string _msg = string.Format("pCompID={0},pType={1},pCount={2},pShiftDate={3},pShift={4}", pCompID, pType, pCount, pShiftDate, pShift);
                Log(pLogFile, _msg);
            } finally { }
        }

        public static void LogHubSend(LogFile pLogFile, int pCount) {
            try {
                string _msg = string.Format("LogHubSend Count={0}", pCount);
                Log(pLogFile, _msg);
            } finally { }
        }

        public static string GetExceptionMsg(Exception ex) {
            string _errMsg = string.Empty;
            try {
                _errMsg = (ex.Message ?? string.Empty) + Environment.NewLine + "-------" + Environment.NewLine + (ex.StackTrace ?? string.Empty);
                if (ex.InnerException != null) {
                    _errMsg += ex.InnerException.Message ?? string.Empty;
                    if (ex.InnerException.InnerException != null) {
                        _errMsg += ex.InnerException.InnerException.Message ?? string.Empty;
                        if (ex.InnerException.InnerException.InnerException != null) {
                            _errMsg += ex.InnerException.InnerException.InnerException.Message ?? string.Empty;
                        }
                    }
                }
            } catch (Exception subEx) {
                _errMsg = subEx.Message;
            }
            return _errMsg;
        }

        public static void Log(LogFile pFileType, string pQueryType, string pQueryName, int pClientCnt, long pCompNo, string pMachineNames, string pFuncName, string pQueryParms) {
            LogType _logType = ChangeFileTypeToLogType(pFileType);
            string _msg = string.Format("pQueryType:{0},pQueryName={1},pClientCnt={2}:{3},pCompNo={4}", pQueryType, pQueryName, pClientCnt, pMachineNames, pCompNo);
            if (_logType == LogType.Trace) {
                //Logger _log = LogManager.GetLogger("requestLogger");

                LogEventInfo theEvent = new LogEventInfo(LogLevel.Trace, "", "");
                theEvent.Properties["queryType"] = pQueryType;
                theEvent.Properties["queryName"] = pQueryName;
                theEvent.Properties["clientCnt"] = pClientCnt;
                theEvent.Properties["compNo"] = pCompNo;
                theEvent.Properties["machineNames"] = pMachineNames;
                theEvent.Properties["funcName"] = pFuncName;
                theEvent.Properties["queryParms"] = pQueryParms;
                _Log.Log(theEvent);
            } else {
                Log(pFileType, _msg);
            }
            ConsoleWrite(_msg);
        }

        private static void ConsoleWrite(string pMsg) {
            Console.Write(DateTime.Now.ToString("HH:mm:ss "));
            Console.WriteLine(pMsg);
        }

        public static LogType ChangeFileTypeToLogType(LogFile pLogFile) {
            LogType _logType = LogType.Debug;
            switch (pLogFile) {
                case LogFile.DataChanged:
                    _logType = LogType.Trace;
                    break;

                case LogFile.QNData:
                    _logType = LogType.Warn;
                    break;

                case LogFile.Connect:
                    _logType = LogType.Fatal;
                    break;

                case LogFile.Info:
                    _logType = LogType.Info;
                    break;

                case LogFile.Error:
                    _logType = LogType.Error;
                    break;

                default:
                    break;
            }
            return _logType;
        }
    }
}