using Newtonsoft.Json;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.OpCentralBid.Helpers {
    public static class SyncLogWsUtil {
        public static void WriteWsOp(ApiWsOpNewOrEditGameModel pIns, SyncLogModel pLog, string pParam, string pResult) {
            try {
                pLog.wContent = (pLog.wContent ?? string.Empty) + pParam + JsonConvert.SerializeObject(pIns);
                pLog.wResult = (pLog.wResult ?? string.Empty) + pResult;
                SyncLogUtil.WriteSyncLog(pLog);
            } catch (Exception _ex) {
                ErrLogUtil.WriteEvtLog("", _ex);
            }
        }

        public static void WriteWsOp(ApiWsOpUpdateBaseModel pApi) {
            try {
                string _apiName = pApi.GetType().ToString();
                string _content = JsonConvert.SerializeObject(pApi);
                SyncLogModel _log = new SyncLogModel() {
                    wApiName = _apiName,
                    wContent = _content,
                    wImportKey = pApi.pImportKey,
                    wImportRid = pApi.pImportRid
                };
                SyncLogUtil.WriteSyncLog(_log);
            } catch (Exception _ex) {
                ErrLogUtil.WriteEvtLog("", _ex);
            }
        }

        public static void WriteWsOpResult(ApiWsOpUpdateBaseModel pApi, object pResult) {
            try {
                string _apiName = pApi.GetType().ToString();
                string _content = JsonConvert.SerializeObject(pApi);
                string _result = string.Empty;
                if (pResult != null) {
                    _result = (pResult is string) ? pResult.ToString() : JsonConvert.SerializeObject(pResult);
                }
                SyncLogModel _log = new SyncLogModel() {
                    wApiName = _apiName,
                    wContent = _content,
                    wImportKey = pApi.pImportKey,
                    wImportRid = pApi.pImportRid,
                    wResult = _result
                };
                SyncLogUtil.WriteSyncLog(_log);
            } catch (Exception _ex) {
                ErrLogUtil.WriteEvtLog("", _ex);
            }
        }

        /// <summary>
        /// pApiJason, pApi is null
        /// </summary>
        /// <param name="pApiJason"></param>
        /// <param name="pApi"></param>
        public static void WriteWsOpJason(string pApiJason, ApiWsOpBaseModel pApi) {
            try {
                string _apiName = pApi.GetType().ToString();
                string _content = pApiJason;
                SyncLogModel _log = new SyncLogModel() {
                    wApiName = _apiName,
                    wContent = _content,
                    wImportKey = pApi.pImportKey,
                    wImportRid = pApi.pImportRid
                };
                SyncLogUtil.WriteSyncLog(_log);
            } catch (Exception _ex) {
                ErrLogUtil.WriteEvtLog("", _ex);
            }
        }

        public static void WriteWsOp(ApiWsOpBaseModel pApi) {
            try {
                string _apiName = pApi.GetType().ToString();
                string _content = JsonConvert.SerializeObject(pApi);
                SyncLogModel _log = new SyncLogModel() {
                    wApiName = _apiName,
                    wContent = _content,
                    wImportKey = pApi.pImportKey,
                    wImportRid = pApi.pImportRid
                };
                SyncLogUtil.WriteSyncLog(_log);
            } catch (Exception _ex) {
                ErrLogUtil.WriteEvtLog("", _ex);
            }
        }

        public static void WriteWsOpResult(ApiWsOpBaseModel pApi, object pResult) {
            try {
                string _apiName = pApi.GetType().ToString();
                string _content = JsonConvert.SerializeObject(pApi);
                string _result = string.Empty;
                if (pResult != null) {
                    _result = (pResult is string) ? pResult.ToString() : JsonConvert.SerializeObject(pResult);
                }
                SyncLogModel _log = new SyncLogModel() {
                    wApiName = _apiName,
                    wContent = _content,
                    wImportKey = pApi.pImportKey,
                    wImportRid = pApi.pImportRid,
                    wResult = _result
                };
                SyncLogUtil.WriteSyncLog(_log);
            } catch (Exception _ex) {
                ErrLogUtil.WriteEvtLog("", _ex);
            }
        }

        public static void WriteWsOpResultJason(string pApiJason, object pResult, ApiWsOpBaseModel pApi) {
            try {
                string _apiName = pApi.GetType().ToString();
                string _content = pApiJason;
                string _result = string.Empty;
                if (pResult != null) {
                    _result = (pResult is string) ? pResult.ToString() : JsonConvert.SerializeObject(pResult);
                }
                SyncLogModel _log = new SyncLogModel() {
                    wApiName = _apiName,
                    wContent = _content,
                    wImportKey = pApi.pImportKey,
                    wImportRid = pApi.pImportRid,
                    wResult = _result
                };
                SyncLogUtil.WriteSyncLog(_log);
            } catch (Exception _ex) {
                ErrLogUtil.WriteEvtLog("", _ex);
            }
        }

        public static void WriteWsOp(ApiWsOpNewOrEditGameModel pIns, SyncLogModel pLog) {
            WriteWsOp(pIns, pLog, string.Empty, string.Empty);
        }

        public static void WriteWsOp(ApiWsOpUpdModel pUpd, SyncLogModel pLog) {
            try {
                pLog.wContent = JsonConvert.SerializeObject(pUpd);
                SyncLogUtil.WriteSyncLog(pLog);
            } catch (Exception _ex) {
                ErrLogUtil.WriteEvtLog("", _ex);
            }
        }

        public static void WriteWsOp(object pUpd, SyncLogModel pLog) {
            try {
                if (pUpd != null) {
                    pLog.wContent = JsonConvert.SerializeObject(pUpd);
                }

                SyncLogUtil.WriteSyncLog(pLog);
            } catch (Exception _ex) {
                ErrLogUtil.WriteEvtLog("", _ex);
            }
        }

        public static void WsOpResult(object pWsOp, string pApiName, object pResult, string pContentFrom = "OperateOutsideDS_Result") {
            try {
                string _result = string.Empty;
                if (pResult != null) {
                    if (pResult is string) {
                        _result = pResult.ToString();
                    } else {
                        _result = JsonConvert.SerializeObject(pResult);
                    }
                }
                if (string.IsNullOrEmpty(pContentFrom)) {
                    pContentFrom = "OperateOutsideDS_Result";
                }
                SyncLogModel _log = new SyncLogModel() {
                    wApiName = pApiName,
                    wTableName = "eOperateTran",
                    wContentFrom = "OperateOutsideDS_Result",
                    wResult = _result,
                    wAction = "I/U"
                };
                SyncLogWsUtil.WriteWsOp(pWsOp, _log);
            } catch (Exception _ex) {
                ErrLogUtil.WriteEvtLog("", _ex);
            }
        }

        public static void NewOrEditGameLogBeforeInsertDb(ApiWsOpNewOrEditGameModel pIns, object pParam, object pPara2 = null) {
            try {
                string _param1 = (pParam != null) ? JsonConvert.SerializeObject(pParam) : string.Empty;
                string _param2 = (pPara2 != null) ? pPara2.ToString() : string.Empty;
                SyncLogModel _log = new SyncLogModel() {
                    wApiName = "NewOrEditGameLog",
                    wTableName = "eOperateTran",
                    wContentFrom = "OperateOutsideDS_BeforeInsertDb",
                    wContent = _param1 + _param2,
                    wAction = "I/U"
                };
                SyncLogWsUtil.WriteWsOp(pIns, _log);
            } catch (Exception _ex) {
                ErrLogUtil.WriteEvtLog("", _ex);
            }
        }
    }
}