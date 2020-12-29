using RollsMary.Data.Infos.OpCentralDb;
using System;

namespace RollsMary.WebAPI.OpCentralBid.Helpers {
    public class ErrLogUtil {
        public static NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
        public static void WriteEvtLog(Exception ex) {
            WriteEvtLog(string.Empty, string.Empty, ex);
        }

        public static void WriteEvtLog(string pSrc, Exception ex) {
            WriteEvtLog(string.Empty, pSrc, ex);
        }

        public static void WriteEvtLog(string pType, string pSrc, Exception ex) {
            try {
                WriteEvtLog(pType, pSrc, ex, "");
            } catch (Exception _ex) {// can not wirte data to database
                try {
                    _Log.Fatal(_ex);
                } catch { }
            }
        }

        public static void WriteEvtLog(string pType, string pSrc, Exception ex, string pParam, int? pMainCompNo = null, int? pCompNo = null) {
            string _msg = String.Empty;
            int? _return = -1;
            try {
                pSrc = GetPrexString(pSrc, 30);
                pType = pType ?? string.Empty;
                pParam = pParam ?? string.Empty;
                string _exInfo = GetExceptionMsg(ex);
                string _info = pType + "\r\n" + _exInfo + "\r\n" + pParam;
                OpCentralInfo _opCnetralInfo = new OpCentralInfo();
                Data.RequestModels.OpCentralDb.WriteErrorLogRt _rt = new Data.RequestModels.OpCentralDb.WriteErrorLogRt() {
                    pMainCompNo = pMainCompNo ?? -1,
                    pCompNo= pCompNo ?? -1,
                    pLogCode= pSrc ?? string.Empty,
                    pLogInfo= _info,
                };
                _opCnetralInfo.WriteErrorLog(_rt, ref _return, ref _msg);
                
                //
            } catch (Exception _ex) {// can not wirte data to database
                                     // _Log.Fatal(_ex);
            }

            try {
                _Log.Fatal(ex);
            } catch { }
        }

        public static string GetPrexString(string pStr, int pSize) {
            try {
                if (string.IsNullOrEmpty(pStr) || pStr.Trim().Length <= pSize) {
                    return pStr;
                }
                return pStr.Trim().Substring(0, pSize);
            } catch (Exception _ex) {
            }
            return string.Empty;
        }

        public static void WriteEvtLog(string pType, string pSrc, string pLogInfo, string pParam, int? pMainCompNo = null, int? pCompNo = null) {
            string _msg = String.Empty;
            int? _return = -1;
            try {
                OpCentralInfo _opCnetralInfo = new OpCentralInfo();
                Data.RequestModels.OpCentralDb.WriteErrorLogRt _rt = new Data.RequestModels.OpCentralDb.WriteErrorLogRt() {
                    pMainCompNo = pMainCompNo ?? -1,
                    pCompNo = pCompNo ?? -1,
                    pLogCode = pSrc ?? string.Empty,
                    pLogInfo = pType + "\r\n" + pLogInfo + "\r\n" + pParam,
                };
                _opCnetralInfo.WriteErrorLog(_rt, ref _return, ref _msg);
            } catch (Exception _ex) {// can not wirte data to database
                try {
                    _Log.Fatal(_ex);
                } catch { }
            }
        }

        public static string GetExceptionMsg(Exception ex) {
            string _errMsg = string.Empty;
            try {
                _errMsg = ex.Message ?? string.Empty + Environment.NewLine + "-------" + Environment.NewLine + ex.StackTrace ?? string.Empty;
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