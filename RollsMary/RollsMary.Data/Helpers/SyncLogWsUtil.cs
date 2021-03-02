using Newtonsoft.Json;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;

namespace RollsMary.Data.Helpers {
    public static class SyncLogWsUtil {
        public static void WriteWsOp(object pUpd, SyncLogModel pLog) {
            try {
                if (pUpd != null) {
                    pLog.wContent= JsonConvert.SerializeObject(pUpd);
                }

                SyncLogUtil.WriteSyncLog(pLog);
            }catch(Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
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
                AcsUtils.WriteEvtLog("", _ex);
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
                AcsUtils.WriteEvtLog("", _ex);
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
                AcsUtils.WriteEvtLog("", _ex);
            }
        }
    }

}
