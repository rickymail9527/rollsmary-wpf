using CRM.Data.DataContext.StaticSysContext;
using Newtonsoft.Json;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Data.Helpers {

    public class SyncLogUtil {
        public static NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        public static void WriteSyncLog(SyncLogModel pLog) {
            try {
                WriteSyncLog(pLog.wCompNo, pLog.wCageCodeIn, pLog.wAgentCode, pLog.wAgentCode, pLog.wApiName, pLog.wTableName, pLog.wImportRid, pLog.wImportKey, pLog.wContentFrom, pLog.wContent, pLog.wAction, pLog.wResult);
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                _Log.Fatal(_ex);
            }
            //NLOG
            try {
                _Log.Fatal(JsonConvert.SerializeObject(pLog));
            }
            catch (Exception) {
            }
        }

        private static void WriteSyncLog(int? pCompNo, string bCageCodeIn, string pAgentCodeIn, string pAgentCode, string pApiName, string pTableName, long? pImportRid, string pImportKey, string pContentFrom, string pContent, string pAction, string pResult) {
            try {
                string _msg = string.Empty;
                using (StaticSysDataContext _db = new StaticSysDataContext()) {
                    _db.WriteSyncLog(pCompNo, bCageCodeIn, pAgentCodeIn, pAgentCode, pApiName, pTableName, pImportRid, pImportKey, pContentFrom, pContent, pAction, pResult, ref _msg);
                }
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
            }
        }

        public static List<GetSyncLogLstResult> GetSyncLogList(int pSize, ref string pMsg) {
            List<GetSyncLogLstResult> _lst = new List<GetSyncLogLstResult>();
            try {
                string _msg = string.Empty;
                using (StaticSysDataContext _db = new StaticSysDataContext()) {
                    _lst = _db.GetSyncLogLst(pSize, ref _msg).ToList();
                }
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
            }
            return _lst;
        }
    }
}