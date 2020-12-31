using Newtonsoft.Json;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Data.Helpers {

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

        public enum OperateTranAction {

            Call_Suncity_NewOrEditGame = 0,
            Call_Suncity_StartGame,
            Call_Suncity_AddCapital,
            Call_Suncity_CancelGame,
            Call_Suncity_CloseGame,
            Call_Suncity_Settlement,
            Call_Suncity_BidGame,
            Call_Suncity_PushNewTranForBid,

            Call_Central_NewOrEditGame,
            Call_Central_StartGame,
            Call_Central_AddCapital,
            Call_Central_CancelGame,
            Call_Central_CloseGame,
            Call_Central_Settlement,
            Call_Central_BidGame,
            Call_Central_PushNewTranForBid,

            Call_TaiWan_NewOrEditGame,
            Call_TaiWan_StartGame,
            Call_TaiWan_AddCapital,
            Call_TaiWan_CancelGame,
            Call_TaiWan_CloseGame,
            Call_TaiWan_Settlement,
            Call_TaiWan_BidGame,
            Call_TaiWan_PushNewTranForBid,

            Response_NewOrEditGame,
            Response_StartGame,
            Response_AddCapital,
            Response_CancelGame,
            Response_CloseGame,
            Response_Settlement,
            Response_BidGame,
            Response_PushNewTranForBid,
            Response_PostDataImmediately
        }
    }
}