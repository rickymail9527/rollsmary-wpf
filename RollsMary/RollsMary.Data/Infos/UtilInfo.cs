using PushSharp;
using PushSharp.Android;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.RequestModels;
using System;
using System.Linq;

namespace RollsMary.Data.Infos {

    public class UtilInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_MainDB = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString_MainDB;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;

        //public spqCheckBeforeProcessResult CheckBeforeProcess(CheckBeforeProcessRt pRt, ref string pStatus, ref string pMsg) {
        //    spqCheckBeforeProcessResult _rtn = null;
        //    try {
        //        if (pRt != null) {
        //            using (spRollexDataContext _spDbCtx = new spRollexDataContext()) {
        //                _spDbCtx.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //                _rtn = _spDbCtx.spqCheckBeforeProcess(pRt.bMainCompNo, pRt.bCageCodeIn, pRt.wInputDate, pRt.wInputShift, pRt.wCurrentUserRid, pRt.wGetTime_mUsr,
        //                    pRt.wUpdDt, pRt.wNeedActionCode, pRt.wUserActionCode, pRt.wUserLineGrp, pRt.wAction, pRt.wEntry, pRt.wRecKey, pRt.wFormName,
        //                    pRt.wAuthFunction, ref pStatus, ref pMsg).FirstOrDefault();
        //            }
        //        }
        //        return _rtn;
        //    }
        //    catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //       AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public spqGetLoginInfoResult GetLoginInfo(GetLoginInfoRt pRt, ref string pMsg) {
        //    spqGetLoginInfoResult _rtn = null;
        //    try {
        //        if (pRt != null) {
        //            using (spRollexDataContext _spDbCtx = new spRollexDataContext()) {
        //                _spDbCtx.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //                _rtn = _spDbCtx.spqGetLoginInfo(pRt.wCompMainNo, pRt.wCageMainCodeIn, pRt.bMainCompNo, pRt.bCageCodeIn, pRt.wLineGrp, pRt.wAdj_Date, pRt.wAdj_Shift, pRt.wUsrRid,
        //                    ref pMsg).FirstOrDefault();
        //            }
        //        }
        //        return _rtn;
        //    }
        //    catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //       AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<spqGetCompCageListResult> GetCompCageLst(GetCompCageRt pRt, ref string pMsg) {
        //    List<spqGetCompCageListResult> _rtnList = null;
        //    try {
        //        if (pRt != null) {
        //            using (spRollexDataContext _spDbCtx = new spRollexDataContext()) {
        //                _spDbCtx.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //                _rtnList = _spDbCtx.spqGetCompCageList(pRt.bMainCompNo, pRt.wShowCompNo, pRt.wShowCageCodeIn, pRt.wShowType, pRt.wLineGrp, ref pMsg).ToList();
        //            }
        //        }
        //        return _rtnList;
        //    }
        //    catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //       AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<mCountry> GetCountry(OnlyBaseRt pRt, ref string pMsg) {
        //    List<mCountry> _rtnList = null;
        //    try {
        //        using (Rollex_OperateEntities _dbCtx = new Rollex_OperateEntities()) {
        //            _dbCtx.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _rtnList = _dbCtx.mCountry.ToList();
        //        }
        //        pMsg = ResultMsg.OK.ToString();
        //        return _rtnList;
        //    }
        //    catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //       AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public string GenAccessToken(GenAccessTokenRt pRt, ref string pMsg) {
            try {
                string _token = System.Guid.NewGuid().ToString();
                string _msg = string.Empty;
                DateTime _dtCur = DateTime.UtcNow.AddHours(8);
                string _valid = "Y";
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                    _spDbCtx.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _spDbCtx.SetTokenInsert(_token, _dtCur, _valid, pRt.bUsrId, pRt.pParam, pRt.bIp, ref _msg);
                }
                //pMsg = _msg;
                pMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                return _token;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UtilInfo.GenAccessToken", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string UseAccessToken(string bToken, bool remove, ref string pMsg) {
            string _param = string.Empty;
            try {
                string _removeStr = remove ? "Y" : "N";
                string _msg = string.Empty;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                    _spDbCtx.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _spDbCtx.GetUseAccessToken(bToken, _removeStr, DateTime.Now, string.Empty, string.Empty, ref _param, ref _msg);
                    pMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                }
                return _param;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UtilInfo.UseAccessToken", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //public string GetPeriodCodeIn(int pCompNo, DateTime? pInputDate, DateTime? pInputTime, ref string pMsg) {
        //    string _periodCodeIn = string.Empty;
        //    try {
        //        DateTime _now = DateTime.UtcNow.AddHours(8);
        //        using (spRollexDataContext _spDbCtx = new spRollexDataContext()) {
        //            _spDbCtx.CommandTimeout = AcsUtils.GetTimeoutTime();
        //            _spDbCtx.spqGetPeriodCodeInByParam(pCompNo, pInputDate, pInputTime, _now, ref _periodCodeIn, ref pMsg);
        //        }
        //    }
        //    catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //       AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _periodCodeIn;
        //}

        //public List<eCompShift> GetECompShiftByCompAndDateTime(int pCompNo, DateTime pDateTime) {
        //    try {
        //        DateTime _now = DateTime.UtcNow.AddHours(8);
        //        using (Rollex_OperateEntities _dbCtx = new Rollex_OperateEntities()) {
        //            _dbCtx.CommandTimeout = AcsUtils.GetTimeoutTime();
        //            return _dbCtx.eCompShift.Where(q => q.wCompNo == pCompNo && q.wStartDateTime <= pDateTime && pDateTime <= (q.wEndDateTime ?? _now) && q.wLineGrp == "").ToList();
        //        }
        //    }
        //    catch (System.Exception _ex) {
        //       AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<eAppsRegistrationInfo> GetEAppsRegistrationInfoByAppsID(string pAppsID) {
        //    try {
        //        using (Rollex_OperateEntities _dbCtx = new Rollex_OperateEntities()) {
        //            _dbCtx.CommandTimeout = AcsUtils.GetTimeoutTime();
        //            return _dbCtx.eAppsRegistrationInfo.Where(q => q.wAppsID == pAppsID).ToList();
        //        }
        //    }
        //    catch (System.Exception _ex) {
        //       AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //#region mSysTable

        //public mSysTable getMSYSValue(string pItemCode) {
        //    try {
        //        mSysTable _value = null;
        //        if (string.IsNullOrEmpty(pItemCode) == false) {
        //            using (Rollex_OperateEntities _dbCtx = new Rollex_OperateEntities()) {
        //                _dbCtx.CommandTimeout = AcsUtils.GetTimeoutTime();
        //                _value = _dbCtx.mSysTable.Where(q => q.wItemCode == pItemCode).FirstOrDefault();
        //            }
        //        }

        //        return _value;
        //    }
        //    catch (Exception _ex) {
        //       AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public string getMSYSValueByItemCode(string pItemCode) {
        //    try {
        //        string _value = "";
        //        if (string.IsNullOrEmpty(pItemCode) == false) {
        //            using (Rollex_OperateEntities _dbCtx = new Rollex_OperateEntities()) {
        //                _dbCtx.CommandTimeout = AcsUtils.GetTimeoutTime();
        //                if (_dbCtx.mSysTable.Where(q => q.wItemCode == pItemCode).Any()) {
        //                    _value = _dbCtx.mSysTable.Where(q => q.wItemCode == pItemCode).Select(s => s.wValue).FirstOrDefault() ?? "";
        //                }
        //            }
        //        }

        //        return _value;
        //    }
        //    catch (Exception _ex) {
        //       AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(AcsUtils.GetExceptionMsg(_ex));
        //    }
        //}

        //public List<mSysTable> GetmSysTableByType(string pType) {
        //    try {
        //        List<mSysTable> _rtnList = new List<mSysTable>();
        //        using (Rollex_OperateEntities _db = new Rollex_OperateEntities()) {
        //            _db.CommandTimeout = AcsUtils.GetTimeoutTime();
        //            _rtnList = _db.mSysTable.Where(w => w.wType == pType).ToList();
        //        }

        //        return _rtnList;
        //    }
        //    catch (Exception ex) {
        //       AcsUtils.WriteEvtLog("", ex);
        //        throw new Exception(AcsUtils.GetExceptionMsg(ex));
        //    }
        //}

        //public List<spqSysTableListResult> GetSysTableList(string pItemCode, string pType) {
        //    try {
        //        List<spqSysTableListResult> _rtnList = new List<spqSysTableListResult>();
        //        using (spRollexDataContext _db = new spRollexDataContext()) {
        //            string _msg = "";
        //            _rtnList = _db.spqSysTableList(pType, pItemCode, ref _msg).ToList();

        //            if (_msg != "OK")
        //                throw new Exception(_msg);

        //            return _rtnList;
        //        }
        //    }
        //    catch (Exception _ex) {
        //       AcsUtils.WriteEvtLog("GetErrorLogList", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //#endregion mSysTable

        public void OperateAppPushNotification(string pRegistrationID, string pJson, bool pSendNow = true) {
            try {
                var push = new PushBroker();

                //Wire up the events for all the services that the broker registers
                //push.OnNotificationSent += NotificationSent;
                //push.OnChannelException += ChannelException;
                //push.OnServiceException += ServiceException;
                //push.OnNotificationFailed += NotificationFailed;
                //push.OnDeviceSubscriptionExpired += DeviceSubscriptionExpired;
                //push.OnDeviceSubscriptionChanged += DeviceSubscriptionChanged;
                //push.OnChannelCreated += ChannelCreated;
                //push.OnChannelDestroyed += ChannelDestroyed;

                //---------------------------
                // ANDROID GCM NOTIFICATIONS
                //---------------------------
                //Configure and start Android GCM
                //IMPORTANT: The API KEY comes from your Google APIs Console App, under the API Access section,
                //  by choosing 'Create new Server key...'
                //  You must ensure the 'Google Cloud Messaging for Android' service is enabled in your APIs Console
                if (pSendNow) {
                    string _senderID = "944213124327";
                    string _senderAuthToken = "AIzaSyACdMJOxVUItiWt8uTLTXAaBzk9y8ltzuw";
                    string _applicationIDPackageName = "com.acs.RollexOperate";

                    push.RegisterGcmService(new GcmPushChannelSettings(_senderID, _senderAuthToken, _applicationIDPackageName));
                    //Fluent construction of an Android GCM Notification
                    //IMPORTANT: For Android you MUST use your own RegistrationId here that gets generated within your Android app itself!

                    push.QueueNotification(new GcmNotification().ForDeviceRegistrationId(pRegistrationID)//pRegistrationID)
                                      .WithJson(pJson));

                    //Stop and wait for the queues to drains
                    push.StopAllServices();
                }
                else {
                    // WriteApiLog(0, "OP_PUSH_NOTIFICATION", pRegistrationID, pJson, "O", "Rollex", "", 0);
                }
            }
            catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //public List<spqGetErrorLogListResult> GetErrorLogList(int pSize, ref string pMsg) {
        //    try {
        //        using (spRollexDataContext _db = new spRollexDataContext()) {
        //            return _db.spqGetErrorLogList(pSize, ref pMsg).ToList();
        //        }
        //    }
        //    catch (Exception _ex) {
        //       AcsUtils.WriteEvtLog("GetErrorLogList", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public string TestDbDbml(ref string pMsg) {
        //    List<spqCompanyListResult> _rtnList = null;
        //    string _conn = string.Empty;
        //    try {
        //        using (spRollexDataContext _spDbCtx = new spRollexDataContext()) {
        //            _conn = _spDbCtx.Connection.ConnectionString;
        //            _rtnList = _spDbCtx.spqCompanyList(0, ref pMsg).ToList();
        //        }
        //        // return _rtnList.Count().ToString();
        //    }
        //    catch (System.Exception _ex) {
        //       AcsUtils.WriteEvtLog("", _ex);
        //        pMsg = _ex.Message + "<br/>" + EncryptionConn(_conn) + "**<br/>";
        //    }
        //    return string.Format("Status:{0}<br/> spqCompanyList records:{1}", pMsg, (_rtnList != null) ? _rtnList.Count() : 0);
        //}

        //public string TestEdmx(ref string pMsg) {
        //    string _conn = string.Empty;
        //    try {
        //        string pItemCode = "COMPANY_GROUP_ID";
        //        string _value = "";

        //        if (string.IsNullOrEmpty(pItemCode) == false) {
        //            using (Rollex_OperateEntities _dbCtx = new Rollex_OperateEntities()) {
        //                _conn = "=" + _dbCtx.Connection.DataSource + "," + _dbCtx.Connection.Database + _dbCtx.Connection.ConnectionString;

        //                if (_dbCtx.mSysTable.Where(q => q.wItemCode == pItemCode).Any()) {
        //                    _value = _dbCtx.mSysTable.Where(q => q.wItemCode == pItemCode).FirstOrDefault().wValue;
        //                }
        //            }
        //        }

        //        return string.Format("Status:OK<br/>{0},mSysTable value={1}", pItemCode, _value);
        //    }
        //    catch (Exception _ex) {
        //       AcsUtils.WriteEvtLog("", _ex);
        //        return AcsUtils.GetExceptionMsg(_ex) + "<br/>" + EncryptionConn(_conn) + "**<br/>";
        //    }
        //}

        private string EncryptionConn(string pConn) {
            try {
                if (string.IsNullOrEmpty(pConn)) {
                    return string.Empty;
                }
                //DataSource=gz-sql08r2\SQL2012;Initial Catalog=Rollex_Operate;User ID=csharp;Password
                pConn = pConn.Replace(" ", "").ToLower();
                string _enc = string.Empty;

                int _index = pConn.IndexOf("datasource");
                if (_index > 0) {
                    pConn = " " + pConn.Substring((_index + 10), pConn.Length - _index - 10) + " ";
                }
                _index = pConn.IndexOf("password");
                if (_index > 0) {
                    pConn = pConn.Substring(0, _index - 3);
                }
                pConn = pConn.Replace("datasource", "").Replace("initialcatalog", "").Replace("userid", "");
                int _count = pConn.Count();
                for (int i = 0; i < _count; i++) {
                    if (i > 5 && i % 6 == 0) {
                        _enc += "*";
                    }
                    else {
                        _enc += pConn[i];
                    }
                }
                return _enc;
            }
            catch (Exception) {
            }
            return string.Empty;
        }

        public string WriteUserEnquiryLog(WriteUserEnquiryLogRt pRt, ref string pMsg) {
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_MainDB)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.WriteUserEnquiryLog_V2(pRt.pRecordType, pRt.pComputerName, pRt.pMacAddress, pRt.pAgentCodeIn, pRt.pPage,
                            pRt.pPageName, pRt.pAction, pRt.pImgType, pRt.pCompNo, pRt.pUserRID, pRt.pActionDesc);
                    pMsg = "OK";
                }
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("WriteUserEnquiryLog", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }
    }
}