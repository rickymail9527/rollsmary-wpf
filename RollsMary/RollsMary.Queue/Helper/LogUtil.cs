using RollsMary.Queue.DataContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Diagnostics;

namespace RollsMary.Queue.Helper {
    /// <summary>
    /// Trace|Debug|Info|Warn|Error|Fatal
    //Trace: Queue Load Data信息，e.g.Load了eApiLog多少条Record.
    //Debug: 每次执行一条Record 前Log一次(為了方便Check問題，Debug是包含了Info, Warn, Fatal)
    //Info: Record 更新成功的Log一次
    //Warn: Record更新失败的Log一次
    //Error:有异常的Error Log一次
    //Fatal:成功后再重复Call的Log一次
    /// </summary>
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

        public static void Log(LogType pLogType, Exception pEx, GetApiLogQueueResult pData, string pDesc) {
            try {
                string _msg = string.Format("{0}, {1}", GetApiLogQueueDataFormat(pData, pDesc), GetExceptionMsg(pEx));
                Log(pLogType, _msg);
            } finally { }
        }

        public static void Log(LogType pLogType, Exception pEx, GetQueProcsResult pData, string pDesc) {
            try {
                string _msg = string.Format("{0}, {1}", GetQueProcsDataFormat(pData, pDesc), GetExceptionMsg(pEx));
                Log(pLogType, _msg);
            } finally { }
        }
        public static void Log(LogType pLogType, GetApiLogQueueResult pData, string pDesc) {
            try {
                string _msg = GetApiLogQueueDataFormat(pData, pDesc);
                Log(pLogType, _msg);
            } finally { }
        }

        public static void Log(LogType pLogType, GetQueProcsResult pData, string pDesc) {
            try {
                string _msg = GetQueProcsDataFormat(pData, pDesc);
                Log(pLogType, _msg);
            } finally { }
        }

        public static void LogListDesc(object pData, string pDesc) {
            string _shortDesc = "";
            int _count = 0;
            if (pData is List<GetApiLogQueueResult>) {
                List<GetApiLogQueueResult> _list = pData as List<GetApiLogQueueResult>;
                _shortDesc += " ApiLog ";
                if (_list != null && _list.Count() > 0) {
                    _count = _list.Count();
                    int _loop = 0;
                    string _lastGroup = string.Empty;
                    foreach (var item in _list) {
                        if (item.pRecordGroup != _lastGroup) {
                            _shortDesc += string.Format("Group={0}:", item.pRecordGroup);
                        }
                        _lastGroup = item.pRecordGroup;
                        _shortDesc += string.Format("#{0}R{1} RowID={2}-{3} ,", GetCallTimeShort(item.pCallTime), item.pShowOrder, item.RowID, item.wFailCnt);
                        _loop++;
                        if (_loop / 10 == 1) {
                            _loop = _loop - 10;
                            _shortDesc += "\r\n";
                        }
                    }
                }

            } else if (pData is List<GetQueProcsResult>) {
                List<GetQueProcsResult> _list = pData as List<GetQueProcsResult>;
                _shortDesc += " QueProcs ";
                if (_list != null && _list.Count() > 0) {
                    _count = _list.Count();
                    int _loop = 0;
                    string _lastGroup = string.Empty;
                    foreach (var item in _list) {
                        if (item.pRecordGroup != _lastGroup) {
                            _shortDesc += string.Format("Group={0}:", item.pRecordGroup);
                        }
                        _lastGroup = item.pRecordGroup;
                        _shortDesc += string.Format("#{0}P{1} RowID={2},", GetCallTimeShort(item.pCallTime), item.pShowOrder, item.RowID);
                        _loop++;
                        if (_loop / 10 == 1) {
                            _loop = _loop - 10;
                            _shortDesc += "\r\n";
                        }
                    }
                }
            }

            Log(LogType.Trace, string.Format("{0}, Total={1},\r\n{2}", pDesc, _count, _shortDesc));
        }

        private static string GetApiLogQueueDataFormat(GetApiLogQueueResult pData, string pDesc) {
            pDesc = pDesc ?? "";
            string _keyDesc = string.Empty;
            string _desc = pDesc;
            string _d1CallApiExtInfo = string.Empty;
            try {
                int _DescBlankIndex = pDesc.IndexOf(" ");
                if (_DescBlankIndex > 0 & _DescBlankIndex < 15) {
                    _keyDesc = pDesc.Substring(0, _DescBlankIndex);
                    _desc = pDesc.Replace(_keyDesc, "");
                    _keyDesc = _keyDesc + " ";
                }


            } catch { }

            string _msg = string.Empty;


            if (_keyDesc.Contains("D1.CallApi")) {
                _d1CallApiExtInfo = string.Format("\r\n****pTaskKey={0},pMaxThread={1},pDataCnt={2},pLastThreadRemainCnt={3},pTotalDataCnt={4},pNewTaskCount={5},pEachSubTaskSize={6}(Max),\r\n" +
                    "****pTotalApiDataCnt={7},pCurrApiDate={8},pPrevApiDate={9},pIncKey={10},pExclusiveKey={11}\r\n",
                   pData.pTaskKey, pData.pMaxThread, pData.pDataCnt, pData.pLastThreadRemainDataCnt, pData.pTotalDataCnt, pData.pNewTaskCount, pData.pEachSubTaskSize,
                   pData.pTotalApiLogDataCnt, FormatDateTime(pData.pCurrApiLogDateTime), FormatDateTime(pData.pPrevApiLogDateTime), pData.pInclusiveKeyTypes, pData.pExclusiveKeyTypes);
                if (pData.wQueueType == "SMARTAPI") {
                    _keyDesc = _keyDesc.Replace("D1.CallApi", "D1.SmartApi");
                    _desc = "CallApi" + _desc;
                }
            }

            if (pData.pStepDDoneDateTime != null) {
                TimeSpan _ts = (DateTime)(pData.pStepDDoneDateTime ?? DateTime.Now) - (DateTime)(pData.pStepCStartDoingDateTime ?? DateTime.Now);
                TimeSpan _ts1 = (DateTime)(pData.pStepDDoneDateTime ?? DateTime.Now) - pData.pStepAGetDataDateTime;
                _d1CallApiExtInfo += string.Format("\r\n**Duration:{0} Seconds,From GetDate:{1} Seconds, GetDate:{2},Assign:{3},Doing:{4},Done:{5},",
                        _ts.TotalSeconds.ToString("0.00"),
                        _ts1.TotalSeconds.ToString("0.00"),
                        FormatDateTime(pData.pStepAGetDataDateTime),
                        FormatDateTime(pData.pStepBAssignTaskDateTime),
                        FormatDateTime(pData.pStepCStartDoingDateTime),
                        FormatDateTime(pData.pStepDDoneDateTime));
            }

            _msg = string.Format("{0},{1}#{2}R{3} RowID={4},wReferRID={5},wFailCnt={6},ApiLog wApiName={7}, {8}, wQueueType={9}, wCurDateTime={10},wUpdDt={11},wStatus={12} {13}wResponse={14}",
                          _keyDesc, pData.pRecordGroup, GetCallTimeShort(pData.pCallTime), pData.pShowOrder, pData.RowID, pData.wReferRID, pData.wFailCnt, pData.wApiName, _desc, pData.wQueueType, FormatDateLongTime(pData.wCurDateTime), FormatDateLongTime(pData.wUpdDt), pData.wStatus, _d1CallApiExtInfo, pData.wResponse);

            return _msg;
        }

        public static string FormatDateTime(DateTime? pDate, string pFormat = "HH:mm:ss.ffff") {
            if (pDate == null) {
                return null;
            }
            return ((DateTime)pDate).ToString(pFormat);
        }

        public static string FormatDateLongTime(DateTime? pDate, string pFormat = "yyyy-MM-dd HH:mm:ss.ffff") {
            if (pDate == null) {
                return null;
            }
            return ((DateTime)pDate).ToString(pFormat);
        }

        private static string GetCallTimeShort(int pCallTime) {
            string _callTimeStr = pCallTime.ToString();
            if(_callTimeStr.Length >= 2) {
                return _callTimeStr.Substring(_callTimeStr.Length - 2, 2);
            }
            return _callTimeStr;
        }

        private static string GetQueProcsDataFormat(GetQueProcsResult pData, string pDesc) {
            string _spParam = ApiUtil.GetStr(pData.wSpParam, 150);
            string _extInfo = string.Empty;
            if (pData.pStepDDoneDateTime != null) {
                TimeSpan _ts = (DateTime)(pData.pStepDDoneDateTime ?? DateTime.Now) - (DateTime)(pData.pStepCStartDoingDateTime ?? DateTime.Now);
                TimeSpan _ts1 = (DateTime)(pData.pStepDDoneDateTime ?? DateTime.Now) - pData.pStepAGetDataDateTime;
                _extInfo += string.Format("\r\n**Duration:{0} Seconds,From GetDate:{1} Seconds, GetDate:{2},Assign:{3},Doing:{4},Done:{5} \r\n",
                       _ts.TotalSeconds.ToString("0.00"),
                       _ts1.TotalSeconds.ToString("0.00"),
                       FormatDateTime(pData.pStepAGetDataDateTime),
                       FormatDateTime(pData.pStepBAssignTaskDateTime),
                        FormatDateTime(pData.pStepCStartDoingDateTime),
                       FormatDateTime(pData.pStepDDoneDateTime));
            }
            string _msg = string.Format("QueProcs Group={0}#{1}P{2} RowID={3}({4}), wSpName={5},wCrtDt={6}, wUpdDt={7}, wStatus={8}, wSpParam={9},{10}", pData.pRecordGroup,GetCallTimeShort(pData.pCallTime), pData.pShowOrder, pData.RowID, pDesc, pData.wSpName, pData.wCrtDt, pData.wUpdDt, pData.wStatus, _spParam, _extInfo);


            return _msg;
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
                //sSource = "Rollsmary.Queue" + _type;
                sSource = "Rollsmary.Queue";
                sLog = "Application";

                if (!EventLog.SourceExists(sSource))
                    EventLog.CreateEventSource(sSource, sLog);

                EventLog.WriteEntry(sSource, pMsg);

            } catch (Exception ex) {

            }
        }


    }
}
