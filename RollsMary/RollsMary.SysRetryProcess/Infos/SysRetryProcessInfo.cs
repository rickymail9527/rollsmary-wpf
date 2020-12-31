using RollsMary.Data;
using RollsMary.SysRetryProcess.DataContext;
using RollsMary.SysRetryProcess.Helper;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.SysRetryProcess.Infos {
    public class SysRetryProcessInfo {
        private string connectionString = string.Empty;
        private string operateConnectionString = string.Empty;
        private string sysRetryProcessConnection = string.Empty;

        public SysRetryProcessInfo() {
            try {
                connectionString = SysRetryProcessUtil.RollsMaryConnectionString;
                operateConnectionString = SysRetryProcessUtil.RollsMaryOperateConnectionString;
                sysRetryProcessConnection = SysRetryProcessUtil.SysRetryProcessConnectionString;
                if (string.IsNullOrEmpty(connectionString)) {
                    connectionString = RollsMary.SysRetryProcess.Properties.Settings.Default.RollsMaryConnectionString;
                }
                if (string.IsNullOrEmpty(operateConnectionString)) {
                    operateConnectionString = RollsMary.SysRetryProcess.Properties.Settings.Default.RollsMary_OperateConnectionString;
                }
                if (string.IsNullOrEmpty(sysRetryProcessConnection)) {
                    sysRetryProcessConnection = RollsMary.SysRetryProcess.Properties.Settings.Default.SysRetryProcessConnectionString;
                }
            } catch {
            }
        }

        public List<GetSysRetryProcessResult> GetSysRetryProcess(string pInclusive, string pExclusive, DateTime? pPrevDateTime, ref DateTime? pCurrDateTime) {
            List<GetSysRetryProcessResult> _rtnList = new List<GetSysRetryProcessResult>();

            try {
                using (SysRetryProcessDataContext _dc = new SysRetryProcessDataContext(sysRetryProcessConnection)) {
                    //object _aa = _dc.GetSysRetryProcess(pInclusive, pExclusive, pPrevDateTime, ref pCurrDateTime);
                    _rtnList = _dc.GetSysRetryProcess(pInclusive, pExclusive, pPrevDateTime, ref pCurrDateTime).ToList();
                }
            } catch (Exception _ex) {
                WriteEvtLog("GetSysRetryProcess", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public void UpdateSysRetryProcess(GetSysRetryProcessResult pSysRetryProcess, string pExtLogMsg = "") {
            try {
                // __info.UpdateApiLog(_apiLog.RowID,   _apiLog.wResponse, _apiLog.wFailCnt, _apiLog.wStatus, _apiLog.wPostData);
                string _response = (pSysRetryProcess.wResponse ?? string.Empty) + ",MachineName=" + SysRetryProcessUtil.MachineName;
                // if (QueueUtil.IsLogCallData == true) {
                SysRetryProcessUtil.UpdateSysRetryProcessOrder++;
                _response = string.Format("pTaskKey={0},UpdateOrder={1}, ", pSysRetryProcess.pTaskKey ?? string.Empty, SysRetryProcessUtil.UpdateSysRetryProcessOrder) + _response;
                // }
                if (pSysRetryProcess.wStatus == 'C') {
                    LogUtil.Log(LogType.Info, pSysRetryProcess, pExtLogMsg + "To Update SysRetryProcess Db-C");
                } else {
                    LogUtil.Log(LogType.Warn, pSysRetryProcess, pExtLogMsg + "To Update SysRetryProcess Db-O");
                }
                using (SysRetryProcessDataContext _dc = new SysRetryProcessDataContext(sysRetryProcessConnection)) {
                    _dc.UpdateSysRetryProcess(pSysRetryProcess.RowID, _response, pSysRetryProcess.wFailCnt, pSysRetryProcess.wStatus, pSysRetryProcess.wPostData);
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex, pSysRetryProcess, pExtLogMsg + "Error to Update SysRetryProcess Db");
                throw new Exception(_ex.Message);
            }
        }

        #region write event log

        public void WriteEvtLog(string pSrc, Exception ex) {
            WriteEvtLog(string.Empty, pSrc, ex, string.Empty);
        }

        public void WriteEvtLog(string pType, string pSrc, Exception ex, string pParam, int? bMainCompNo = null, int? pCompNo = null) {
            string _msg = String.Empty;
            int? _return = -1;
            try {
                pSrc = GetPrexString(pSrc, 30);
                pType = pType ?? string.Empty;
                pParam = pParam ?? string.Empty;
                string _exInfo = GetExceptionMsg(ex);
                string _info = pType + "\r\n" + _exInfo + "\r\n" + pParam;
                using (SysRetryProcessDataContext _db = new SysRetryProcessDataContext(sysRetryProcessConnection)) {
                    _db.WriteErrorLog(bMainCompNo ?? -1, pCompNo ?? -1, pSrc ?? string.Empty, _info, ref _return, ref _msg);
                }
            } catch (Exception) {// can not wirte data to database
            }

            //try {
            //    _Log.Fatal(ex);
            //}
            //catch (Exception) {
            //}
        }

        public string GetPrexString(string pStr, int pSize) {
            try {
                if (string.IsNullOrEmpty(pStr) || pStr.Trim().Length <= pSize) {
                    return pStr;
                }
                return pStr.Trim().Substring(0, pSize);
            } catch (Exception _ex) {
                //_Log.Fatal(_ex);
            }
            return string.Empty;
        }

        public string GetExceptionMsg(Exception ex) {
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
        #endregion

        #region OP_to_RollsMary
        public int OP_SetExt_EOperateSettleProcess(Data.WS_OP.OP_SetExt_EOperateSettleProcessRt pRt, ref int? pErrCode, ref string pMsg) {
            int _count = 0;
            Data.WS_OP.OperateSoapClient _opDbS = new Data.WS_OP.OperateSoapClient();
            try {
                _count = _opDbS.OP_SetExt_EOperateSettleProcess(pRt, ref pErrCode, ref pMsg);
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _count;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _count = -1;
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OP_SetExt_EOPTranDtlSection(Data.WS_OP.OP_SetExt_EOPTranDtlSectionRt pRt, ref string pMsg) {
            int _rtn = 0;
            Data.WS_OP.OperateSoapClient _opDbS = new Data.WS_OP.OperateSoapClient();
            try {
                _rtn = _opDbS.OP_SetExt_EOPTranDtlSection(pRt, ref pMsg);
                if (string.IsNullOrEmpty(pMsg)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtn = -1;
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetOPTranDtlSection_ByRefNoResult> OPDB_GetOPTranDtlSection_ByRefNo(string pRefNo, ref string pMsg) {
            var _rtnList = new List<OPDB_GetOPTranDtlSection_ByRefNoResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(operateConnectionString)) {
                    _rtnList = _dc.OPDB_GetOPTranDtlSection_ByRefNo(pRefNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }

        }
        #endregion

        #region RollsMary_to_OP
        public int OPDB_GetValue_SetPlaceQuitRollTran(Data.WS_OPDB.OPDB_GetValue_SetPlaceQuitRollTranRt pRt, ref string pMsg) {
            int _rtn = 0;
            int? _cntProblemOperateStatusFirst = null;
            int? _cntProblemOperateStatusSecond = null;
            string _message = string.Empty;
            Data.WS_OPDB.OperateDbSoapClient _opDbS = new Data.WS_OPDB.OperateDbSoapClient();
            try {
                _opDbS.OPDB_GetValue_SetPlaceQuitRollTran(pRt, ref _cntProblemOperateStatusFirst, ref _cntProblemOperateStatusSecond, ref _message, ref pMsg);
                if (string.IsNullOrEmpty(pMsg)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<Data.WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult> OPDB_GetValue_eRollTranRecordInsertXML(Data.WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLRt pRt, ref string pMsg) {
            var _rtnList = new List<Data.WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>();
            Data.WS_OPDB.OperateDbSoapClient _opDbS = new Data.WS_OPDB.OperateDbSoapClient();
            try {
                _rtnList = _opDbS.OPDB_GetValue_eRollTranRecordInsertXML(pRt, ref pMsg).ToList();
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int ERollTranRecordInsertXML_OP_SysRetryProcess(XElement pVwRollTranDtlXML, XElement pOperateTranDtlXML, long? pRollTranDtlRID, int? pNewTran, int? pRowCompNo, ref int? pRtnCode, ref string pErrMessage) {
            int _rtn = 0;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.ERollTranRecordInsertXML_OP_SysRetryProcess(pVwRollTranDtlXML, pOperateTranDtlXML, pRollTranDtlRID, pNewTran, pRowCompNo, ref pRtnCode, ref pErrMessage);
                }
                if (AcsUtils.IsOutputMessageOK(pErrMessage, pRtnCode)) {
                    pErrMessage = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pErrMessage = _ex.Message;
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<Data.WS_OPDB.OPDB_GetValue_BindingOperateRefNoResult> OPDB_GetValue_BindingOperateRefNo(Data.WS_OPDB.OPDB_GetValue_BindingOperateRefNoRt pRt, ref string pMsg) {
            var _rtnList = new List<Data.WS_OPDB.OPDB_GetValue_BindingOperateRefNoResult>();
            Data.WS_OPDB.OperateDbSoapClient _opDbS = new Data.WS_OPDB.OperateDbSoapClient();
            try {
                _rtnList = _opDbS.OPDB_GetValue_BindingOperateRefNo(pRt, ref pMsg).ToList();
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int BindingOperateRefNo_OP_SysRetryProcess(long? pRollTranDtlRID, long? pOperateTranDtlRID, string pOperateTranRefNo, long pUpdBy, ref int? pRtnCode, ref string pErrMessage) {
            int _rtn = 0;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.BindingOperateRefNo_OP_SysRetryProcess(pRollTranDtlRID, pOperateTranDtlRID, pOperateTranRefNo, pUpdBy, ref pRtnCode, ref pErrMessage);
                }
                if (string.IsNullOrEmpty(pErrMessage)) {
                    pErrMessage = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pErrMessage = _ex.Message;
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }

        }
        #endregion
    }
}
