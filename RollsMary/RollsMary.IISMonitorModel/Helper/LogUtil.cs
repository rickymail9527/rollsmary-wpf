using System;
using System.Diagnostics;

namespace RollsMary.IISMonitorModel.Helper {
    public static class LogUtil {
        static NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        public static void Log(LogType pLogType, string pMsg) {
            try {
                //為了方便Check問題，Debug是包含了Info, Warn, Fatal
                if (pLogType == LogType.Debug || pLogType == LogType.Info || pLogType == LogType.Warn || pLogType == LogType.Fatal) {
                    _Log.Debug(pMsg);
                }

                switch (pLogType) {
                    case LogType.Trace:
                        _Log.Trace(pMsg);
                        Console.WriteLine(pMsg);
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
                        // Console.WriteLine(pMsg);
                        break;
                    case LogType.Fatal:
                        _Log.Fatal(pMsg);
                        Console.WriteLine(pMsg);
                        break;
                    default:
                        _Log.Trace(pMsg);
                        break;
                }

            } catch (Exception _ex) {
                WriteWindow_EventLog(_ex.InnerException.Message.ToString());
            }


        }

        public static void Log(LogType pLogType, Exception pEx, string pExMsg = "") {
            try {
                Log(pLogType, GetExceptionMsg(pEx) + pExMsg ?? string.Empty);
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

        public static void WriteWindow_EventLog(string pMsg) {
            try {
                pMsg = pMsg ?? string.Empty;

                // write to windows event log
                if (pMsg.Length > 30000) {
                    pMsg = pMsg.Substring(0, 30000);
                }
                string sSource;
                string sLog;
                //string _type = pType.ToString();
                //if (_type.Length > 10) {
                //    _type = _type.Substring(0, 10);
                //}
                //sSource = "IISMonitor" + _type;
                sSource = "IISMonitorService";
                sLog = "Application";

                if (!EventLog.SourceExists(sSource))
                    EventLog.CreateEventSource(sSource, sLog);

                EventLog.WriteEntry(sSource, pMsg);

            } catch (Exception ex) {

            }
        }
    }
}
