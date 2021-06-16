using RollsMary.SysRetryProcess.DataContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SysRetryProcess.Helper {
    /// <summary>
    /// Trace|Debug|Info|Warn|Error|Fatal
    //Trace: SysRetryProcess Load Data信息，e.g.Load了eApiLog多少条Record.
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

            }


        }

        public static void Log(LogType pLogType, Exception pEx, string pExMsg = "") {
            try {
                Log(pLogType, GetExceptionMsg(pEx) + pExMsg ?? string.Empty);
            } finally { }
        }

        public static void Log(LogType pLogType, Exception pEx, GetSysRetryProcessResult pData, string pDesc) {
            try {
                string _msg = string.Format("{0}, {1}", GetSysRetryProcessDataFormat(pData, pDesc), GetExceptionMsg(pEx));
                Log(pLogType, _msg);
            } finally { }
        }

        public static void Log(LogType pLogType, GetSysRetryProcessResult pData, string pDesc) {
            try {
                string _msg = GetSysRetryProcessDataFormat(pData, pDesc);
                Log(pLogType, _msg);
            } finally { }
        }

        public static void LogListDesc(object pData, string pDesc) {
            string _shortDesc = "";
            int _count = 0;
            if (pData is List<GetSysRetryProcessResult>) {
                List<GetSysRetryProcessResult> _list = pData as List<GetSysRetryProcessResult>;
                _shortDesc += " SysRetryProcessLog ";
                if (_list != null && _list.Count() > 0) {
                _count = _list.Count();
                int _loop = 0;
                foreach (var item in _list) {
                    _shortDesc += string.Format("RowID={0}-{1},", item.RowID, item.wFailCnt);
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

        private static string GetSysRetryProcessDataFormat(GetSysRetryProcessResult pData, string pDesc) {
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
                   pData.pTotalSysRetryProcessDataCnt, FormatDateTime(pData.pCurrSysRetryProcessDateTime), FormatDateTime(pData.pPrevSysRetryProcessDateTime), pData.pInclusiveKeyTypes, pData.pExclusiveKeyTypes);
            }

            _msg = string.Format("{0}wTranNo={1},wFailCnt={2},RowID={3}, ,SysRetryProcessLog wApiName={4}, {5}, wQueueType={6}, wCurDateTime={7},wUpdDt={8},wStatus={9} {10}wResponse={11}",
                          _keyDesc, pData.wTranNo, pData.wFailCnt, pData.RowID, pData.wProcessName, _desc, pData.wType, FormatDateLongTime(pData.wCurDateTime), FormatDateLongTime(pData.wUpdDt), pData.wStatus, _d1CallApiExtInfo, pData.wResponse);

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

    }
}
