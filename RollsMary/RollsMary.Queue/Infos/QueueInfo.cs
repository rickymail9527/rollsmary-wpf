using AcsFabric.Data.Helper;
using Microsoft.International.Converters.TraditionalChineseToSimplifiedConverter;
using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.Api.RequestModels;
using RollsMary.Data.Api.ResponseModels;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Queue.Model;
using RollsMary.Queue.Model.Api.RequestModels;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using SMSEngine;
using SMSEngine.Models;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Linq;
using System.Xml;
using System.Xml.Linq;


namespace RollsMary.Queue.Infos {

    public class QueueInfo {
        //因為SMSInfo也是放在類裡面的，所以QueueInfo跟住先
        public class iouOutStanding {
            public string wLang { get; set; }
            public string wUpBody { get; set; }
        }

        private string SUNERPConnectionString = string.Empty;
        private string connectionString = string.Empty;
        private string syncConnectionString = string.Empty;
        private string crmConnectionString = string.Empty;
        private string operateconnectionString = string.Empty;

        public QueueInfo() {
            try {
                connectionString = QueueUtil.RollsMaryConnectionString;
                syncConnectionString = QueueUtil.RollsMarySyncConnectionString;
                crmConnectionString = QueueUtil.CRMConnectionString;
                operateconnectionString = QueueUtil.RollsMary_OperateConnectionString;
                SUNERPConnectionString = QueueUtil.SUNERPConnectionString;
                if (string.IsNullOrEmpty(connectionString)) {
                    connectionString = RollsMary.Queue.Properties.Settings.Default.RollsMaryConnectionString;
                }
                if (string.IsNullOrEmpty(syncConnectionString)) {
                    syncConnectionString = RollsMary.Queue.Properties.Settings.Default.RollsMary_SyncConnectionString;
                }
                if (string.IsNullOrEmpty(crmConnectionString)) {
                    crmConnectionString = RollsMary.Queue.Properties.Settings.Default.CRMConnectionString;
                }
                if (string.IsNullOrEmpty(operateconnectionString)) {
                    operateconnectionString = RollsMary.Queue.Properties.Settings.Default.RollsMary_OperateConnectionString;
                }
                if (string.IsNullOrEmpty(SUNERPConnectionString)) {
                    SUNERPConnectionString = RollsMary.Queue.Properties.Settings.Default.SUNERPConnectionString;
                }
            }
            catch {
            }
        }

        public List<GetApiLogQueueResult> GetApiLogQueue(string pInclusive, string pExclusive, DateTime? pPrevDateTime, ref DateTime? pCurrDateTime) {
            List<GetApiLogQueueResult> _rtnList = new List<GetApiLogQueueResult>();

            try {
                using (QueueDataContext _dc = new QueueDataContext(syncConnectionString)) {
                    _rtnList = _dc.GetApiLogQueue(pInclusive, pExclusive, pPrevDateTime, ref pCurrDateTime).ToList();
                }
            }
            catch (Exception _ex) {
                WriteEvtLog("GetApiLogQueue", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetApiLog_ByRowIDResult GetApiLog_ByRowID(long pRowID) {
            GetApiLog_ByRowIDResult _rtn = null;
            try {
                using (QueueDataContext _dc = new QueueDataContext(syncConnectionString)) {
                    _rtn = _dc.GetApiLog_ByRowID(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
            return _rtn;
        }

        //public void UpdateApiLog(long? pApiRowId, string pResponse, int? pFailCnt, string pStatus, string pPostData) {
        //    try {
        //        using (QueueDataContext _dc = new QueueDataContext(syncConnectionString)) {
        //            _dc.spaUpdateApiLog(pApiRowId, pResponse, pFailCnt, pStatus, pPostData);
        //        }
        //    }
        //    catch (Exception _ex) {
        //        WriteEvtLog("UpdateApiLog", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        ///改為Rollsmary db connectionstring 2017-4-24
        public bool WriteApiLog(int pCompNo, string pApiName, string pQueryStr, string pPostData, string wTranType, Int64? pReferRID, DateTime? pActionDt, string pType) {
            int? _errCode = 0;
            string _errMsg = string.Empty;
            bool _rtn = false;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _dc.WriteApiLog(pCompNo, pApiName, pQueryStr, pPostData, wTranType, "MARY", "", 0, pReferRID, "O", pActionDt, pType, ref _errCode, ref _errMsg);
                }
                _rtn = true;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
            return _rtn;
        }

        public void UpdateApiLog(GetApiLogQueueResult pApiLog, string pExtLogMsg = "") {
            try {
                // __info.UpdateApiLog(_apiLog.RowID,   _apiLog.wResponse, _apiLog.wFailCnt, _apiLog.wStatus, _apiLog.wPostData);
                string _response = (pApiLog.wResponse ?? string.Empty) + ",MachineName=" + QueueUtil.MachineName;
                // if (QueueUtil.IsLogCallData == true) {
                QueueUtil.UpdateApiLogOrder++;
                _response = string.Format("pTaskKey={0},UpdateOrder={1}, ", pApiLog.pTaskKey ?? string.Empty, QueueUtil.UpdateApiLogOrder) + _response;
                // }
                // marco remark at 20170202 
                //if (pApiLog.wStatus == "C") {
                //    LogUtil.Log(LogType.Info, pApiLog, pExtLogMsg + "To Update ApiLog Db-C");
                //}
                if (pApiLog.wStatus != "C") {
                    LogUtil.Log(LogType.Warn, pApiLog, pExtLogMsg + "To Update ApiLog Db-" + pApiLog.wStatus);
                }
                using (QueueDataContext _dc = new QueueDataContext(syncConnectionString)) {
                    _dc.spaUpdateApiLog(pApiLog.RowID, _response, pApiLog.wFailCnt, pApiLog.wStatus, pApiLog.wPostData);
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex, pApiLog, pExtLogMsg + "Error to Update ApiLog Db");
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSDtl_QueueResult> GetSMSDtl(long? pRowId) {
            List<GetSMSDtl_QueueResult> _rtnList = new List<GetSMSDtl_QueueResult>();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetSMSDtl_Queue(pRowId).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public void SetSMSDtl(long? pRowId, string pTranId, string pStatus) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _dc.SetSMSDtl_Queue(pRowId, pTranId, pStatus);
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUOAPP_Agent_ByRowID_QueueResult> GetUOAPP_Agent_ByRowID(long? pRowId) {
            List<GetUOAPP_Agent_ByRowID_QueueResult> _rtnList = new List<GetUOAPP_Agent_ByRowID_QueueResult>();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetUOAPP_Agent_ByRowID_Queue(pRowId).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSUNAPP_Agent_ByRowID_QueueResult> GetSUNAPP_Agent_ByRowID(long? pRowId) {
            List<GetSUNAPP_Agent_ByRowID_QueueResult> _rtnList = new List<GetSUNAPP_Agent_ByRowID_QueueResult>();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetSUNAPP_Agent_ByRowID_Queue(pRowId).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetQueProcsResult> GetQueProcs(DateTime? pPrevDateTime, ref DateTime? pCurrDateTime) {
            List<GetQueProcsResult> _rtnList = new List<GetQueProcsResult>();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetQueProcs(pPrevDateTime, ref pCurrDateTime).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public void ExecuteQueProcs(long? pRowId, ref string pRtnBatchNo, int pDelayTime = Share.Global.Params.DelayTimeQueProcs) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _dc.CommandTimeout = pDelayTime;
                    _dc.ExecuteQueProcs(pRowId, ref pRtnBatchNo);
                }
            }
            catch (Exception _ex) {
                string _exMsg = "ExecuteQueProcs" + string.Format("pRowId={0}", pRowId);
                LogUtil.Log(LogType.Error, _ex, _exMsg);
                UpdateQueProcs(pRowId, QueueUtil.GetErrorMsg(_ex));
                throw new Exception(_ex.Message);
            }
        }

        public void UpdateQueProcs(long? pRowId, string pMsg, string pStatus = null) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _dc.UpdateQueProcs(pRowId, pMsg, pStatus);
                }
            }
            catch (Exception _ex) {
                string _exMsg = "ExecuteQueProcs" + string.Format("pRowId={0}", pRowId);
                LogUtil.Log(LogType.Error, _ex, _exMsg);
                //throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUWarnByDateResult> GetIOUWarnByDate(DateTime pDate, string pMType) {
            List<GetIOUWarnByDateResult> _rtnLst = new List<DataContext.GetIOUWarnByDateResult>();
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnLst = _dc.GetIOUWarnByDate(pDate, pMType).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnLst;
        }

        public List<SetIOUWarnSentResult> SetIOUWarnSent(long pRowID) {
            List<SetIOUWarnSentResult> _rtnLst = new List<DataContext.SetIOUWarnSentResult>();
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnLst = _dc.SetIOUWarnSent(pRowID).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex); ;
                throw new Exception(_ex.Message);
            }
            return _rtnLst;
        }

        public List<GetChipTranInterestRowID_ByBatchNoResult> GetChipTranInterestRowID_ByBatchNo(string pBatchNo) {
            List<GetChipTranInterestRowID_ByBatchNoResult> _rtnLst = new List<DataContext.GetChipTranInterestRowID_ByBatchNoResult>();
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnLst = _dc.GetChipTranInterestRowID_ByBatchNo(pBatchNo).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex); ;
                throw new Exception(_ex.Message);
            }
            return _rtnLst;
        }

        public List<GetSMSRollTranHoldExpiredResult> GetSMSRollTranHoldExpired(long pRowID) {
            List<GetSMSRollTranHoldExpiredResult> _rtnLst = new List<DataContext.GetSMSRollTranHoldExpiredResult>();
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnLst = _dc.GetSMSRollTranHoldExpired(pRowID).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex); ;
                throw new Exception(_ex.Message);
            }
            return _rtnLst;
        }

        public void GetChipIntTmpBatchNo(string pYear, string pMonth, ref string pMsg) {
            int? retCode = 0;
            try {
                DateTime? pUpdDt = DateTime.UtcNow.AddHours(8);
                var _model = new RollsMary.Data.Extension.Settlement.GetChipIntTmpBatchNoSubmitJobModel();
                _model.pYear = pYear;
                _model.pMonth = pMonth;

                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement Xml = null;
                    string _pXMLStr = Transform.ToXML<RollsMary.Data.Extension.Settlement.GetChipIntTmpBatchNoSubmitJobModel>(new List<RollsMary.Data.Extension.Settlement.GetChipIntTmpBatchNoSubmitJobModel>() { _model }).InnerXml;
                    Xml = XElement.Parse(_pXMLStr);
                    //_dc.SubmitJob(Xml, "spaCalcChipTranInterest", ref retCode, ref pMsg);
                    _dc.SetQueProcsChipIntTmpBatchNo("CHIPINTGRP", Xml, ref retCode, ref pMsg);
                }

                if (pMsg == "")
                    pMsg = "OK";
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRM_Agent_ByRowID_QueueResult> GetCRM_Agent_ByRowID(long? pRowId) {
            List<GetCRM_Agent_ByRowID_QueueResult> _rtnList = new List<GetCRM_Agent_ByRowID_QueueResult>();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetCRM_Agent_ByRowID_Queue(pRowId).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCRM_RollTran_QueueResult> GetCRM_RollTran_Queue(string pApiName, long? pReferRID, string pQueryStr) {
            List<GetCRM_RollTran_QueueResult> _rtnList = new List<GetCRM_RollTran_QueueResult>();
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetCRM_RollTran_Queue(pApiName, pReferRID, pQueryStr).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentAccountTypeTran_ByRowIDResult> GetAgentAccountTypeTran_ByRowID(long? pRowId) {
            List<GetAgentAccountTypeTran_ByRowIDResult> _rtnList = new List<GetAgentAccountTypeTran_ByRowIDResult>();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentAccountTypeTran_ByRowID(pRowId).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetDocumentByRefRid_QueueResult> GetDocumentByRefRid(long? pRefRid, string pCategory) {
            List<GetDocumentByRefRid_QueueResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetDocumentByRefRid_Queue(pRefRid, pCategory, "O").ToList();
                }
            }
            catch (System.Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditTran_QueueResult> GetCreditTran_Queue(long? pRowId, string pAgentCodeIn, string pStatus) {
            List<GetCreditTran_QueueResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetCreditTran_Queue(pRowId, pAgentCodeIn, pStatus).ToList();
                }
            }
            catch (System.Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgent_QueueResult> GetAgent_Queue(string pAgentCodeIn) {
            List<GetAgent_QueueResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetAgent_Queue(pAgentCodeIn).ToList();
                }
            }
            catch (System.Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetExpTran_QueueResult> GetExpTran_Queue(long? pRowId) {
            List<GetExpTran_QueueResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetExpTran_Queue(pRowId).ToList();
                }
            }
            catch (System.Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentCard_QueueResult> GetAgentCard_Queue(long? pRowId) {
            List<GetAgentCard_QueueResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentCard_Queue(pRowId).ToList();
                }
            }
            catch (System.Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public void ForeignExpTypeUpdate(string pResponse, ref int? errCode, ref string errMsg) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _dc.eForeignExpTypeUpdate(XElement.Parse(pResponse), ref errCode, ref errMsg);
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCardCashTran_QueueResult> GetAgentCardCashTran_Queue(long? pRowId) {
            List<GetAgentCardCashTran_QueueResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentCardCashTran_Queue(pRowId).ToList();
                }
            }
            catch (System.Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public string GetSysTableValue_ByItemCode(string pItemCode) {
            string _value = string.Empty;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    GetSysTable_ByItemCodeResult _rtn = _dc.GetSysTable_ByItemCode(pItemCode).FirstOrDefault();
                    _value = (_rtn != null) ? _rtn.wValue : null;
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message); ;
            }
            return _value;
        }

        public string GetSysTableValue_ByItemCode_SUNERP(string pItemCode) {
            string _value = string.Empty;
            try {
                using (SUNERPDataContext _dc = new SUNERPDataContext(SUNERPConnectionString)) {
                    GetSysTableValue_ByItemCodeResult _rtn = _dc.GetSysTableValue_ByItemCode(pItemCode).FirstOrDefault();
                    _value = (_rtn != null) ? _rtn.ItemValue : null;
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message); ;
            }
            return _value;
        }

        public void SetApiLogProcessCRMAgentActivities(long pBookingRid, string pBookingType, string pBookingStatus, ref int? pErrCode, ref string pMsg) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _dc.SetApiLogProcessCRMAgentActivities(pBookingRid, pBookingType, pBookingStatus, 0, 'N', ref pErrCode, ref pMsg);
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message); ;
            }

        }

        #region "CaliApi"

        public GetAgentByRowID_QueueResult GetAgentByRowID_Queue(long? pRowID) {
            GetAgentByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetAgentByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetIOUTran_ByRowID_QueueResult GetIOUTran_ByRowID_Queue(long? pRowID) {
            GetIOUTran_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetIOUTran_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public CEN_GetIOUIssueJsonStrResult GetIOUIssueJsonStr(long? pRowID, string pIOUType) {
            CEN_GetIOUIssueJsonStrResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.CEN_GetIOUIssueJsonStr(pRowID, pIOUType).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public CEN_GetIOUSettleJsonStrResult GetIOUSettleJsonStr(long? pRowID, string pIOUType) {
            CEN_GetIOUSettleJsonStrResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.CEN_GetIOUSettleJsonStr(pRowID, pIOUType).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetSpecialIOUTran_View_ByRowID_QueueResult GetSpecialIOUTran_View_ByRowID_Queue(long? pRowID) {
            GetSpecialIOUTran_View_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetSpecialIOUTran_View_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetRollTranDtlRatio_ByReferRID_QueueResult> GetRollTranDtlRatio_ByReferRID_Queue(long? pReferRID) {
            List<GetRollTranDtlRatio_ByReferRID_QueueResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetRollTranDtlRatio_ByReferRID_Queue(pReferRID).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRollTran_ByTranNo_QueueResult> GetRollTran_ByTranNo_Queue(string pTranNo) {
            List<GetRollTran_ByTranNo_QueueResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetRollTran_ByTranNo_Queue(pTranNo).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetRollTranDtl_ByRowID_QueueResult GetRollTranDtl_ByRowID_Queue(long? pRowID) {
            GetRollTranDtl_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetRollTranDtl_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetRollTranDtl_View_ByRowID_QueueResult GetRollTranDtl_View_ByRowID_Queue(long? pRowID) {
            GetRollTranDtl_View_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetRollTranDtl_View_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetSettlePeriod_ByRowID_QueueResult GetSettlePeriod_ByRowID_Queue(long? pRowID) {
            GetSettlePeriod_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetSettlePeriod_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetPlaceShift_ByRowID_QueueResult GetPlaceShift_ByRowID_Queue(long? pRowID) {
            GetPlaceShift_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetPlaceShift_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetExpense_ByRowID_QueueResult GetExpense_ByRowID_Queue(long? pRowID) {
            GetExpense_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetExpense_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetExpTran_ByRowID_Cali_QueueResult GetExpTran_ByRowID_Cali_Queue(long? pRowID) {
            GetExpTran_ByRowID_Cali_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetExpTran_ByRowID_Cali_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetCompShift_FirstRow_QueueResult GetCompShift_FirstRow_Queue(int? pCompNo, string pCageCodeIn) {
            GetCompShift_FirstRow_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetCompShift_FirstRow_Queue(pCompNo, pCageCodeIn).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        /// <summary>
        /// vwChipTran
        /// </summary>
        /// <param name="pRowID"></param>
        /// <returns></returns>
        public GetChipTran_ByRowID_QueueResult GetChipTran_ByRowID_Queue(long? pRowID) {
            GetChipTran_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetChipTran_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetCompShift_ByRowID_QueueResult GetCompShift_ByRowID_Queue(long? pRowID) {
            GetCompShift_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetCompShift_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetRollTran_ByTranNoAgentCodeIn_QueueResult> GetRollTran_ByTranNoAgentCodeIn_Queue(string pTranNo, string pAgentCodeIn) {
            List<GetRollTran_ByTranNoAgentCodeIn_QueueResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetRollTran_ByTranNoAgentCodeIn_Queue(pTranNo, pAgentCodeIn).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetCustWinLossTranDisplay_ByRowID_QueueResult GetCustWinLossTranDisplay_ByRowID_Queue(long? pRowID) {
            GetCustWinLossTranDisplay_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetCustWinLossTranDisplay_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetCapitalTran_ByRowID_QueueResult GetCapitalTran_ByRowID_Queue(long? pRowID) {
            GetCapitalTran_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetCapitalTran_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetChipTran_ByGuid_QueueResult> GetChipTran_ByGuid_Queue(string pGuid) {
            List<GetChipTran_ByGuid_QueueResult> _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetChipTran_ByGuid_Queue(pGuid).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetCustomer_ByRowID_QueueResult GetCustomer_ByRowID_Queue(long? pRowID) {
            GetCustomer_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetCustomer_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetRollTran_View_ByRowID_QueueResult GetRollTran_View_ByRowID_Queue(long? pRowID) {
            GetRollTran_View_ByRowID_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetRollTran_View_ByRowID_Queue(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetAgent_ByAgentCodeIn_LineGrp_QueueResult GetAgent_ByAgentCodeIn_LineGrp_Queue(string pAgentCodeIn, string pLineGrp) {
            GetAgent_ByAgentCodeIn_LineGrp_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetAgent_ByAgentCodeIn_LineGrp_Queue(pAgentCodeIn, pLineGrp).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetSettlePeriod_ByCompAndDateTime_QueueResult GetSettlePeriod_ByCompAndDateTime_Queue(int? pCompNo, string pCageCodeIn, DateTime? pDateTime) {
            GetSettlePeriod_ByCompAndDateTime_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetSettlePeriod_ByCompAndDateTime_Queue(pCompNo, pCageCodeIn, pDateTime).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetAgent_ForCaliSubMsg_ByAgentCodeIn_QueueResult GetAgent_ForCaliSubMsg_ByAgentCodeIn_Queue(string pAgentCodeIn) {
            GetAgent_ForCaliSubMsg_ByAgentCodeIn_QueueResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetAgent_ForCaliSubMsg_ByAgentCodeIn_Queue(pAgentCodeIn).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public CEN_GetIOUAuditJsonStrResult GetIOUAuditJsonStr() {
            CEN_GetIOUAuditJsonStrResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.CEN_GetIOUAuditJsonStr().FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CEN_GetIOUResyncResult> GetIOUResync(string RID) {
            List<CEN_GetIOUResyncResult> _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.CEN_GetIOUResync(RID).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<GetUsrSMSTel_ForMAgentResult> GetUsrSMSTel_ForMAgent(string pAgentCodeIn, ref string pMsg) {
            List<GetUsrSMSTel_ForMAgentResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {

                    _rtnList = _dc.GetUsrSMSTel_ForMAgent(pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// 取得DeialCodeList，電話以逗號隔開, e.g. 86,886 ;  pTelList, e.g. 87654321,87654322
        /// </summary>
        public void GetUsrSMSTel_ForMAgent(string pAgentCodeIn, ref string pDialCodeList, ref string pTelList) {
            string _result = string.Empty;
            string _msg = string.Empty;
            List<GetUsrSMSTel_ForMAgentResult> _getUsrSMSTel_ForMAgentList = GetUsrSMSTel_ForMAgent(pAgentCodeIn, ref _msg);
            if (_msg == "OK" && _getUsrSMSTel_ForMAgentList != null && _getUsrSMSTel_ForMAgentList.Count > 0) {
                pDialCodeList = string.Join(",", _getUsrSMSTel_ForMAgentList.Select(s => s.wDialCode).ToList());
                pTelList = string.Join(",", _getUsrSMSTel_ForMAgentList.Select(s => s.wTel).ToList());

            }
        }

        public int spaSyncOperateSettle(DateTime? pCurDateTime, ref int? pErrCode, ref string pErrMsg) {
            int _rtnCode = 0;
            try {
                using (QueueDataContext _dc = new QueueDataContext(syncConnectionString)) {
                    _rtnCode = _dc.spaSyncOperateSettle(pCurDateTime, ref pErrCode, ref pErrMsg);
                    if (string.IsNullOrEmpty(pErrMsg)) {
                        pErrMsg = "OK";
                    }

                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
            return _rtnCode;
        }

        #endregion "CaliApi"

        #region write event log

        public void WriteEvtLog(string pSrc, Exception ex) {
            WriteEvtLog(string.Empty, pSrc, ex, string.Empty);
        }

        public void WriteEvtLog(string pLocCode, string pLogInfo, int? bMainCompNo = null, int? pCompNo = null) {
            string _msg = String.Empty;
            int? _return = -1;
            try {
                pLocCode = GetPrexString(pLocCode, 30);
                using (RollsMaryDataContext _db = new RollsMaryDataContext(connectionString)) {
                    _db.WriteErrorLog(bMainCompNo ?? -1, pCompNo ?? -1, pLocCode ?? string.Empty, pLogInfo, ref _return, ref _msg);
                }
            }
            catch (Exception) {// can not wirte data to database
            }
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
                using (RollsMaryDataContext _db = new RollsMaryDataContext(connectionString)) {
                    _db.WriteErrorLog(bMainCompNo ?? -1, pCompNo ?? -1, pSrc ?? string.Empty, _info, ref _return, ref _msg);
                }
            }
            catch (Exception) {// can not wirte data to database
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
            }
            catch (Exception _ex) {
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
            }
            catch (Exception subEx) {
                _errMsg = subEx.Message;
            }
            return _errMsg;
        }

        private struct __SMSUserType {
            public const string Agent = "AGENT";
            public const string Customer = "CUST";
            public const string Management = "MANAGE";
        }

        private struct __Lang {
            public const string HKG = "HKG";
        }

        #endregion write event log

        #region sms

        public void GetSMSLvlTemplate(string SMSTemplateType, int RecipientType, string lang, ref List<SMSStage1Model> lv1List, ref List<SMSStage2Model> lv2List, ref List<SMSStage3Model> lv3List) {
            using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                lv1List = _dc.GetSMSLvl1Template(SMSTemplateType, RecipientType, lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage1Model>()).ToList();
                lv2List = _dc.GetSMSLvl2Template(SMSTemplateType, RecipientType, lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage2Model>()).ToList();
                lv3List = _dc.GetSMSLvl3Template(SMSTemplateType, RecipientType, lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage3Model>()).ToList();
            }
        }

        //OP#19874  
        public Share.Models.SMS.SMSIOUModel SetSMSIOUV2(Share.Models.SMS.SMSIOUModel pSMSIOUResult, GetAgentSummaryCredit_UpLvl_V2Result _V2Result) {
            pSMSIOUResult.wIsIOUV2 = "Y";
            pSMSIOUResult.wOutstanding_CAP = _V2Result.wOutstanding_CAP;
            pSMSIOUResult.wOutstanding_IO = _V2Result.wOutstanding_CIO;
            pSMSIOUResult.wOutstanding_CH = _V2Result.wOutstanding_CH;
            pSMSIOUResult.wOutstanding_F_loan = _V2Result.wOutstanding_F_loan;
            pSMSIOUResult.wOutstanding_F_NSettle = _V2Result.wOutstanding_F_NSettle;
            pSMSIOUResult.wOutstanding_Y_loan = _V2Result.wOutstanding_Y_loan;
            pSMSIOUResult.wOutstanding_Y_NSettle = _V2Result.wOutstanding_Y_NSettle;
            pSMSIOUResult.wTTLIOUFreezeAmt = _V2Result.wTTLIOUFreezeAmt;
            //pSMSIOUResult.wTTLOutstanding_CAP = _V2Result.wTTLOutstanding_CAPITAL;
            //pSMSIOUResult.wTTLOutstanding_IO = _V2Result.wTTLOutstanding_IO;
            pSMSIOUResult.wTTLOutstanding_CH = _V2Result.wTTLOutstanding_CH;
            pSMSIOUResult.wTTLOutstanding_F_loan = _V2Result.wTTLOutstanding_F_loan;
            pSMSIOUResult.wTTLOutstanding_F_NSettle = _V2Result.wTTLOutstanding_F_NSettle;
            pSMSIOUResult.wTTLOutstanding_Y_loan = _V2Result.wTTLOutstanding_Y_loan;
            pSMSIOUResult.wTTLOutstanding_Y_NSettle = _V2Result.wTTLOutstanding_Y_NSettle;

            return pSMSIOUResult;
        }

        public List<RollsMary.Share.Models.SMS.SMSResultModel> SetTransferSMS(SetTransferSMSRt pRt, ref string pMsg) {
            List<string> _rtnStrList = new List<string>();
            List<RollsMary.Share.Models.SMS.SMSResultModel> _rtnSMSList = new List<RollsMary.Share.Models.SMS.SMSResultModel>();
            RollsMary.Share.Models.SMS.SMSResultModel _SMSResultModel = new Share.Models.SMS.SMSResultModel();
            try {
                using (SMSEngineCore _se = new SMSEngineCore()) {
                    using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                        string _lang = "zh-TW";
                        string _custlang = "zh-TW";
                        SMSEbola _SMSEbola;
                        SMSEbola _ReturnSMSEbola;
                        string _upLevelKey = "upiou";
                        List<SMSStage1Model> _l1List = new List<SMSStage1Model>();
                        List<SMSStage2Model> _l2List = new List<SMSStage2Model>();
                        List<SMSStage3Model> _l3List = new List<SMSStage3Model>();
                        List<Share.Models.SMS.SMSIOUModel> _SMSIOUList = new List<Share.Models.SMS.SMSIOUModel>();
                        TemplateType _smsEbolaTemplateType = new TemplateType();
                        string _smsTemplateType = "";
                        RecipientType _smsRecipientType = new RecipientType();
                        string _smsEbolaKey = "";
                        GetAgent_ByKeyResult _agent = new GetAgent_ByKeyResult();
                        bool _noUplevelFlow = true;
                        object _smsDataObj = new object();
                        string _smsType = pRt.pSMSType.ToString();
                        SymCryptography _symCrpt = new SymCryptography();
                        Share.Models.SMS.ChipTranStoreModel _ChipTranStore = new Share.Models.SMS.ChipTranStoreModel();
                        GetIOUWarnByRIDResult _IOUWarnByRID = new GetIOUWarnByRIDResult();
                        List<Share.Models.SMS.ChipTranStoreModel> _ChipTranStoreLst = new List<Share.Models.SMS.ChipTranStoreModel>();
                        SMSTelbAgentDailySumModel _dataHeader = new SMSTelbAgentDailySumModel();
                        SMSEasyBetAgentDailyModel _EasyBetAgentDaily = new SMSEasyBetAgentDailyModel();
                        SMSAgentTranLogModel _SMSAgentTranLog = new SMSAgentTranLogModel();
                        List<SMSEasyBetAgentDaily_CustModel> _EasyBetCust = new List<SMSEasyBetAgentDaily_CustModel>();
                        SMSAgentFollowUpdModel _agentfollowupd = new SMSAgentFollowUpdModel();
                        SMSIntroduceFollowStaffModel _introduceFollowStaffModel = new SMSIntroduceFollowStaffModel();
                        SMSAccountTypeUpDownV2Model _AccountTypeUpDownV2Model = new SMSAccountTypeUpDownV2Model();
                        SMSIOUWarnOneDayToOverdueModel _SMSIOUWarnOneDayToOverdue = new SMSIOUWarnOneDayToOverdueModel();
                        //2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包
                        SMSTelebetWalletAgentAssignPointModel _SMSTelebetWalletAgentAssignPoint = new SMSTelebetWalletAgentAssignPointModel();
                        SMSTelebetWalletCustFundOutModel _SMSTelebetWalletCustFundOut = new SMSTelebetWalletCustFundOutModel();
                        SMSIOUModel _SMSIOUResult = new SMSIOUModel();
                        //OP#16177 生日訊息
                        SMSBirthDayRemindModel _SMSBirthDayRemind = new SMSBirthDayRemindModel();
                        SMSGlobalModel _globalModel = new SMSGlobalModel();
                        bool _displayUserIdOnly = _dc.GetSysTable_ByItemCode("SMS_DISPLAYUSERIDONLY").Select(s => s.wValue).FirstOrDefault() == "Y";

                        Model.DailyExpModel _DailyExp = new Model.DailyExpModel();

                        List<SMSEbola> _SMSList = new List<SMSEbola>();
                        List<eSMSTelDtl> _SMSTelDtl = new List<eSMSTelDtl>();
                        List<GetUsrSMSTelResult> _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                        List<GetUsrSMSTel_ForManageResult> _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                        List<GetTelebetAgentDailySumResult> _telbAgentDailySumLst = new List<GetTelebetAgentDailySumResult>();
                        List<GetAgentLevelLst_ByAgentCodeInResult> _AgentLevelLstList = new List<GetAgentLevelLst_ByAgentCodeInResult>();
                        List<GetSMSLineIOUOutstandingResult> _SMSLineIOUOutstanding = new List<GetSMSLineIOUOutstandingResult>();
                        GetTelbCustomer_ByRowIDResult _telbCust = new GetTelbCustomer_ByRowIDResult();
                        List<GetSMSAgentIdentityLstResult> _SMSAgentIdentityLst = new List<GetSMSAgentIdentityLstResult>();


                        string newCapitalStr = "";
                        string newLeaveStr = "";
                        List<string> ManageSMSTypeList = new List<string>();
                        string _custWrittenLang = "HKG";
                        string _telStr = "";
                        string _commStr = "";
                        string _telb_LuckyStar_AgentCode = "ELS888";
                        string _telb_Elite_AgentCode = "EO388888";
                        string _telb_JD_AgentCode = "JD666";
                        string _magWebSite = "www.mag818.com";
                        string _JDWebSite = "www.jianda88.com";
                        string _ELTWebSite = "www.jyvip666.com";
                        string _SCMv3WebSite = "https://scm888.com";
                        string _SCDNv3WebSite = "https://scdn888.com";
                        string _SCPPv3WebSite = "https://scpp888.com";

                        string _isEnable_SMS_Welcome_V2 = "N";
                        string _upLvCustWrittenLang = "";
                        bool _isUpLvCust = false;
                        string _identityStr = "";

                        List<GetSMSAgentFollowResult> _SMSAgentFollow = new List<GetSMSAgentFollowResult>();
                        List<GetSMSAgentFollowResult> AgentFollowLst = new List<GetSMSAgentFollowResult>();
                        List<SMSAgentFollowModel> _agentFollowLst = new List<SMSAgentFollowModel>();
                        List<string> TeamFollowLst = new List<string>();
                        string[] _smsTypeToFollowStaff = { SMSTemplateType.SMS_IOUWARN,SMSTemplateType.SMS_EASYBET_AGENTDAILY,SMSTemplateType.SMS_IOUWARN_ONEDAYTOOVERDUE,
                                                           SMSTemplateType.SMS_ACCOUNTTYPE, SMSTemplateType.SMS_BIRTHDAY_REMINDER_FOLLOW,
                                                           SMSTemplateType.SMS_IOU,SMSTemplateType.SMS_IOURTN,//R#55392
														   SMSTemplateType.SMS_IOURTN_FOREIGN, SMSTemplateType.SMS_IOURTN_OPERATE,
                                                           SMSTemplateType.SMS_SCMV3_EASYBET_AGENT_DAILY,
                                                           SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT,
                                                           SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT,
                                                           SMSTemplateType.SMS_AGENTPROFILECREDITSET,
                                                           SMSTemplateType.SMS_AGENTACCOUNTTYPE_G,
                                                };
                        string[] _smsTypeToFollowTeam = { SMSTemplateType.SMS_CUSTWINLOSS_EXIT, SMSTemplateType.SMS_CUSTWINLOSS_OPEN,
                                                          SMSTemplateType.SMS_BIRTHDAY_REMINDER_FOLLOW, SMSTemplateType.SMS_IOU,SMSTemplateType.SMS_IOURTN,//R#55392
                                                          SMSTemplateType.SMS_IOURTN_FOREIGN, SMSTemplateType.SMS_IOURTN_OPERATE,//R#55392
                                                          SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT,
                                                          SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT,
                                                };
                        string[] _MDStaffFollowSMSLst = { SMSTemplateType.SMS_IOU,SMSTemplateType.SMS_IOURTN,//R#55392
                                                          SMSTemplateType.SMS_EASYBET_AGENTDAILY,
                                                          SMSTemplateType.SMS_IOURTN_FOREIGN, SMSTemplateType.SMS_IOURTN_OPERATE,//R#55392
													      SMSTemplateType.SMS_SCMV3_EASYBET_AGENT_DAILY
                                                        };

                        string[] _MDStaffFollowSMSLst_MainInCharge = { SMSTemplateType.SMS_IOUWARN };

                        string[] _FollowLevel3Lst = { SMSTemplateType.SMS_IOU.ToString(), SMSTemplateType.SMS_IOURTN,//OP#19874  
                                                SMSTemplateType.SMS_IOURTN_FOREIGN.ToString(), SMSTemplateType.SMS_IOURTN_OPERATE.ToString(),
                                                SMSTemplateType.SMS_IOU_FOREIGN.ToString(),SMSTemplateType.SMS_IOU_OPERATE.ToString()};
                        string[] _FollowNoUpLevelLst = { };

                        //OP#19874  以下8行代碼為新增加的變量
                        string _IS_SMS_IOU_V2 = _dc.GetSysTable_ByItemCode_SMS("IS_SMS_IOU_V2").Select(s => s.wValue).FirstOrDefault() ?? "N";
                        string _SpecialEnquiryTel = "";
                        List<GetSMSAgentRelation_DisplayResult> _agentRelationLst = new List<GetSMSAgentRelation_DisplayResult>();
                        List<GetSMSAgentCreditLabelResult> _agentCreditLabelLst = new List<GetSMSAgentCreditLabelResult>();
                        List<GetSMSIOURefNoResult> _SMSIOURefNo = new List<GetSMSIOURefNoResult>();
                        GetSMSBPlaySettleResult _BPlaySettle = new GetSMSBPlaySettleResult();
                        GetSMSCustChipResult _CustChipTranStore = new GetSMSCustChipResult();
                        Share.Models.SMS.SMSCapitalTranModel _SMSCapitalTran = new Share.Models.SMS.SMSCapitalTranModel();



                        SMSEasyBetDailyModel _EasyBetDaily = new SMSEasyBetDailyModel();
                        List<SMSEasyBetDaily_TypeModel> _EasyBetType = new List<SMSEasyBetDaily_TypeModel>();

                        switch (pRt.pSMSType) {
                            case SMSTemplateType.SMS_SCMV3_TELB_NEWCUSTOMER:
                            case SMSTemplateType.SMS_SCMV3_TELB_RESENDPW:
                            case SMSTemplateType.SMS_SCMV3_TELB_RESETPW:
                            case SMSTemplateType.SMS_SCMV3_TELB_EXIT:
                                _telb_LuckyStar_AgentCode = _dc.GetSysTable_ByItemCode_SMS("TELEBET_LUCKYSTAR_AGENTCODE").Select(s => s.wValue).FirstOrDefault() ?? "ELS888";
                                _telb_Elite_AgentCode = _dc.GetSysTable_ByItemCode_SMS("TELEBET_ELITE_AGENTCODE").Select(s => s.wValue).FirstOrDefault() ?? "EO388888";
                                _telb_JD_AgentCode = _dc.GetSysTable_ByItemCode_SMS("TELEBET_JD_AGENTCODE").Select(s => s.wValue).FirstOrDefault() ?? "JD666";

                                _magWebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_MAG_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "www.mag818.com";
                                _JDWebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_JD_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "www.jianda88.com";
                                _ELTWebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_ELT_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "www.jyvip666.com";
                                _SCMv3WebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_SCMV3_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "https://scm888.com";
                                _SCDNv3WebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_SCDNV3_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "https://scdn888.com";
                                _SCPPv3WebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_SCPPV3_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "https://scpp888.com";
                                break;
                        }

                        switch (pRt.pSMSType) {
                            case SMSTemplateType.SMS_STORE:
                            case SMSTemplateType.SMS_MTH_INTER_WORK:
                            case SMSTemplateType.SMS_MONTHLYINT:
                            case SMSTemplateType.SMS_CHIPI:
                            case SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER://OP#19874
                                #region SMS_STORE

                                //if (pRt.pSMSType SMSTemplateType.SMS_STORE== SMSTemplateType.SMS_STORE.ToString()) {
                                //_ChipTranStore = _dc.GetSMSChip(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                decimal _ttlAmt = 0;
                                if (pRt.pRowIDList != null) {
                                    foreach (long RowID in pRt.pRowIDList) {
                                        _ChipTranStore = _dc.GetSMSChip(RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                        _ttlAmt += _ChipTranStore.wTtlCashChip;
                                    }
                                }
                                else {
                                    _ChipTranStore = _dc.GetSMSChip(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                    _ttlAmt += _ChipTranStore.wTtlCashChip;
                                }
                                _ChipTranStore.wTtlCashChip = _ttlAmt;
                                if (_ChipTranStore.wType == 'B') {
                                    _smsEbolaTemplateType = TemplateType.SMS_STORE;
                                    _smsTemplateType = SMSTemplateType.SMS_STORE;
                                }
                                else {
                                    _smsEbolaTemplateType = TemplateType.SMS_CHIPI;
                                    _smsTemplateType = SMSTemplateType.SMS_CHIPI;
                                    _smsType = SMSTemplateType.SMS_CHIPI.ToString();
                                }

                                _agent = _dc.GetAgent_ByKey(_ChipTranStore.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "store";
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _ChipTranStore;

                                pRt.pCageCName = _ChipTranStore.wCageCName;
                                pRt.pCageEName = _ChipTranStore.wCageEName;
                                pRt.pCompNo = _ChipTranStore.wCompNo;
                                pRt.pCageCodeIn = _ChipTranStore.wCageCodeIn;

                                //#OP#19874 
                                if (pRt.pSMSType == SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER) {
                                    List<GetSMSCRMCashTransferCounterResult> _CRMCashTransferCounterLst = _dc.GetSMSCRMCashTransferCounter(pRt.pGuid).ToList();
                                    if (_CRMCashTransferCounterLst.Count() > 0) {
                                        pRt.pCageCName = _CRMCashTransferCounterLst.FirstOrDefault().wTransferSMSName;
                                        pRt.pCageEName = pRt.pCageCName;
                                        _SpecialEnquiryTel = _CRMCashTransferCounterLst.FirstOrDefault().wTel;
                                    }
                                    _smsType = SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER;
                                }

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _ChipTranStore.wUsrId : (_ChipTranStore.wUsrId + " " + _ChipTranStore.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _ChipTranStore.wAuthByUsrId : (_ChipTranStore.wAuthByUsrId + " " + _ChipTranStore.wAuthByCName);
                                break;

                            #endregion SMS_STORE

                            //}

                            case SMSTemplateType.SMS_EXPDAILY_COMPLEX:
                                _smsEbolaTemplateType = TemplateType.SMS_EXPDAILY_COMPLEX;
                                _smsTemplateType = SMSTemplateType.SMS_EXPDAILY_COMPLEX;
                                _smsType = SMSTemplateType.SMS_EXPDAILY_COMPLEX.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    _smsEbolaKey = "DailyExp";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                }
                                break;
                            case SMSTemplateType.SMS_EXPDAILY_V3:
                                _smsEbolaTemplateType = TemplateType.SMS_EXPDAILY_V3;
                                _smsTemplateType = SMSTemplateType.SMS_EXPDAILY_V3;
                                _smsType = SMSTemplateType.SMS_EXPDAILY_V3.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    _smsEbolaKey = "DailyExp";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                }
                                break;
                            case SMSTemplateType.SMS_IOUWARN:
                                _smsEbolaTemplateType = TemplateType.SMS_IOUWARN;
                                _smsTemplateType = SMSTemplateType.SMS_IOUWARN;
                                _smsType = SMSTemplateType.SMS_IOUWARN.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    _smsEbolaKey = "IOUWarn";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                }
                                break;
                            case SMSTemplateType.SMS_TELB_AGENT_DAILY_SUM:
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_AGENT_DAILY_SUM;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_AGENT_DAILY_SUM;
                                _smsType = SMSTemplateType.SMS_TELB_AGENT_DAILY_SUM.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    //Get agent details
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();

                                    //Bind data model
                                    _telbAgentDailySumLst = _dc.GetTelebetAgentDailySum(pRt.pAgentCodeIn, pRt.pDate).ToList();
                                    _dataHeader = _telbAgentDailySumLst.Select(s => s.CastWithPropertyNames<SMSTelbAgentDailySumModel>()).FirstOrDefault();
                                    _dataHeader.wDataList = _telbAgentDailySumLst.OrderBy(o => o.wTelebetCustNum)
                                                                                 .ThenBy(t => t.wCurrCode)
                                                                                 .ThenByDescending(t => t.wTelbBPlayRatio)
                                                                                 .Select(s => s.CastWithPropertyNames<SMSTelbAgentDailySumModel>()).ToList();

                                    _dataHeader.wAgentWrittenLang = _agent.wWrittenLang;
                                    _dataHeader.wDate = pRt.pDate;
                                    _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    _smsEbolaKey = "TelbDailySum";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _dataHeader;
                                }
                                break;
                            case SMSTemplateType.SMS_CRM_ROOMBOOKING_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_ROOMBOOKING_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_ROOMBOOKING_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_ROOMBOOKING_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });

                                }
                                break;
                            case SMSTemplateType.SMS_CRM_ROOMBOOKINGAGENCY_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_ROOMBOOKINGAGENCY_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_ROOMBOOKINGAGENCY_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_ROOMBOOKINGAGENCY_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });

                                }
                                break;
                            case SMSTemplateType.SMS_CRM_CHECKINBOOKING_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_CHECKINBOOKING_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_CHECKINBOOKING_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_CHECKINBOOKING_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });
                                }

                                break;
                            case SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_AIRTICKETBOOKING_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });

                                }
                                break;
                            case SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });

                                }
                                break;
                            case SMSTemplateType.SMS_CRM_HELIBOOKING_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_HELIBOOKING_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_HELIBOOKING_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_HELIBOOKING_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });

                                }
                                break;
                            case SMSTemplateType.SMS_CRM_SHOWBOOKING_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_SHOWBOOKING_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_SHOWBOOKING_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_SHOWBOOKING_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });

                                }
                                break;
                            case SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_PRIVATEPLANEBOOKING_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });

                                }
                                break;
                            case SMSTemplateType.SMS_CRM_FERRYBOOKING_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_FERRYBOOKING_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_FERRYBOOKING_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_FERRYBOOKING_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });

                                }
                                break;
                            case SMSTemplateType.SMS_CRM_LEADINGBOOKING_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_LEADINGBOOKING_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_LEADINGBOOKING_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_LEADINGBOOKING_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = pRt.pExtNo });
                                }
                                break;
                            case SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = pRt.pExtNo });
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_TOURGUIDEBOOKING_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });
                                }
                                break;
                            case SMSTemplateType.SMS_EASYBET_AGENTDAILY:
                                _EasyBetAgentDaily = _dc.GetEasyBetAgentDailySMSInfo(pRt.pAgentCodeIn, pRt.pDate).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSEasyBetAgentDailyModel>()).FirstOrDefault();
                                _EasyBetCust = _dc.GetEasyBetAgentDailySMSCustLst(pRt.pAgentCodeIn, pRt.pDate).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSEasyBetAgentDaily_CustModel>()).ToList();
                                _EasyBetAgentDaily.wDate = pRt.pDate;
                                _EasyBetAgentDaily.wCustLst = _EasyBetCust;

                                _smsEbolaTemplateType = TemplateType.SMS_EASYBET_AGENTDAILY;
                                _smsTemplateType = SMSTemplateType.SMS_EASYBET_AGENTDAILY;
                                _smsType = SMSTemplateType.SMS_EASYBET_AGENTDAILY.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _EasyBetAgentDaily.wWrittenLang = _agent.wWrittenLang;
                                    _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    _smsEbolaKey = "easybet";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _EasyBetAgentDaily;
                                }
                                break;
                            case SMSTemplateType.SMS_AGENTTRAN:
                                _SMSAgentTranLog = _dc.GetSMSAgentTranLog(pRt.pRowID, 'N').Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSAgentTranLogModel>()).FirstOrDefault();

                                _smsEbolaTemplateType = TemplateType.SMS_AGENTTRAN;
                                _smsTemplateType = SMSTemplateType.SMS_AGENTTRAN;
                                _smsType = SMSTemplateType.SMS_AGENTTRAN.ToString();

                                if (!string.IsNullOrEmpty(_SMSAgentTranLog.wAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(_SMSAgentTranLog.wAgentCodeIn).FirstOrDefault();
                                    _EasyBetAgentDaily.wWrittenLang = _agent.wWrittenLang;
                                    _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    _smsEbolaKey = "tranlog";
                                    _smsRecipientType = RecipientType.MANAGEMENT;
                                    _smsDataObj = _SMSAgentTranLog;
                                }

                                if (!string.IsNullOrEmpty(_SMSAgentTranLog.wLineGrp)) {
                                    ManageSMSTypeList.Add(SMSTemplateType.SMS_AGENTTRAN.ToString() + "_" + _SMSAgentTranLog.wLineGrp);
                                }
                                else {
                                    ManageSMSTypeList.Add(_smsType);
                                }

                                break;
                            case SMSTemplateType.SMS_AGENT_FOLLOW_UPD:
                                #region SMS_AGENT_FOLLOW_UPD
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _agentfollowupd = pRt.pSMSAgentFollowUpdModel;

                                _agentfollowupd.wAgentCode_Display = _agent.wAgentCode_Display;
                                _agentfollowupd.wAgentCName = _agent.wCName;
                                _agentfollowupd.wAgentType = _agent.wAgentType; // "<wtxtAgentType_" + (string.IsNullOrEmpty(_agent.wAgentType) ? "GAMBLERS" : _agent.wAgentType) + ">";
                                _agentfollowupd.wNickName = _agent.wNickName;

                                _smsEbolaKey = "FollowUpd";
                                _smsEbolaTemplateType = TemplateType.SMS_AGENT_FOLLOW_UPD;
                                _smsTemplateType = SMSTemplateType.SMS_AGENT_FOLLOW_UPD;
                                _smsRecipientType = RecipientType.MANAGEMENT;
                                _smsDataObj = _agentfollowupd;
                                break;
                            case SMSTemplateType.SMS_IOUWARN_ONEDAYTOOVERDUE:
                                _SMSIOUWarnOneDayToOverdue = _dc.GetSMSIOUWarnOneDayToOverdue(pRt.pExtNo).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUWarnOneDayToOverdueModel>()).FirstOrDefault();

                                _smsEbolaTemplateType = TemplateType.SMS_IOUWARN_ONEDAYTOOVERDUE;
                                _smsTemplateType = SMSTemplateType.SMS_IOUWARN_ONEDAYTOOVERDUE;
                                _smsType = SMSTemplateType.SMS_IOUWARN_ONEDAYTOOVERDUE.ToString();

                                if (_SMSIOUWarnOneDayToOverdue != null && !string.IsNullOrEmpty(_SMSIOUWarnOneDayToOverdue.wAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(_SMSIOUWarnOneDayToOverdue.wAgentCodeIn).FirstOrDefault();
                                    _smsEbolaKey = "iouwarn";
                                    _smsRecipientType = RecipientType.MANAGEMENT;
                                    _smsDataObj = _SMSIOUWarnOneDayToOverdue;
                                }
                                break;
                            case SMSTemplateType.SMS_ACCOUNTTYPE:
                                if (pRt.pResult == "ACCOUNTTYPE_UPV2SMS") {//戶口升級
                                    _AccountTypeUpDownV2Model = _dc.GetSMSAccountTypeUpV2(pRt.pRowID).Select(s => s.CastWithPropertyNames<SMSAccountTypeUpDownV2Model>()).FirstOrDefault();
                                    _smsEbolaTemplateType = TemplateType.SMS_ACCOUNTTYPEUP_V2;
                                    _smsTemplateType = SMSTemplateType.SMS_ACCOUNTTYPEUP_V2;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _AccountTypeUpDownV2Model.wAgentCodeIn, "", "Y").ToList();
                                }
                                else if (pRt.pResult == "ACCOUNTTYPE_NEARLYDOWNV2SMS") {//戶口即將降級
                                    _AccountTypeUpDownV2Model = _dc.GetSMSAccountTypeNearlyDownV2(pRt.pRowID).Select(s => s.CastWithPropertyNames<SMSAccountTypeUpDownV2Model>()).FirstOrDefault();
                                    _smsEbolaTemplateType = TemplateType.SMS_ACCOUNTTYPENEARLYDOWN_V2;
                                    _smsTemplateType = SMSTemplateType.SMS_ACCOUNTTYPENEARLYDOWN_V2;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _SMSAgentFollow = _dc.GetSMSAgentFollow("", pRt.pRowID, _AccountTypeUpDownV2Model.wAgentCodeIn, "DEVELOP", "Y").ToList();
                                }

                                pRt.pActionDt = _AccountTypeUpDownV2Model.wActionDt;//需要定時發送
                                _agent = _dc.GetAgent_ByKey(_AccountTypeUpDownV2Model.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _AccountTypeUpDownV2Model.wWrittenLang = _lang;
                                _smsEbolaKey = "AgentAccountType";
                                _smsDataObj = _AccountTypeUpDownV2Model;
                                break;
                            case SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF:
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _introduceFollowStaffModel = _dc.GetSMSIntroduceFollowStaff(pRt.pAgentCodeIn).Select(s => s.CastWithPropertyNames<SMSIntroduceFollowStaffModel>()).FirstOrDefault();

                                _smsEbolaKey = "IntroduceFollowStaff";
                                switch (pRt.pResult) {
                                    case "SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL3":
                                        _smsEbolaTemplateType = TemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL3;
                                        _smsTemplateType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL3;
                                        break;
                                    case "SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9":
                                        _smsEbolaTemplateType = TemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9;
                                        _smsTemplateType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9;
                                        break;
                                    case "SMS_INTRODUCE_FOLLOWSTAFF_GAMBLERS_LVL3":
                                        _smsEbolaTemplateType = TemplateType.SMS_INTRODUCE_FOLLOWSTAFF_GAMBLERS_LVL3;
                                        _smsTemplateType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF_GAMBLERS_LVL3;
                                        break;
                                    default://大部分情況下應該都是4-9層的，所以用於默認
                                        _smsEbolaTemplateType = TemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9;
                                        _smsTemplateType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9;
                                        break;
                                }

                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _introduceFollowStaffModel;
                                break;
                            //OP#16177 生日訊息
                            case SMSTemplateType.SMS_BIRTHDAY:
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _SMSBirthDayRemind = _dc.GetSMSBirthDayRemind(pRt.pAgentCodeIn, pRt.pActionDt, pRt.pTranType).Select(S => S.CastWithPropertyNames<Share.Models.SMS.SMSBirthDayRemindModel>()).FirstOrDefault();
                                if (pRt.pTranType == "BIRTHDAY_REMIND_BOSSSMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_BIRTHDAY_REMIND_BOSS;
                                    _smsTemplateType = SMSTemplateType.SMS_BIRTHDAY_REMIND_BOSS;
                                    _smsRecipientType = RecipientType.MANAGEMENT;
                                    ManageSMSTypeList.Add(SMSTemplateType.SMS_BIRTHDAY_REMIND_BOSS);
                                }
                                else if (pRt.pTranType == "BIRTHDAY_REMIND_MANAGESMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_BIRTHDAY_REMIND_MANAGE;
                                    _smsTemplateType = SMSTemplateType.SMS_BIRTHDAY_REMIND_MANAGE;
                                    _smsRecipientType = RecipientType.MANAGEMENT;
                                    ManageSMSTypeList.Add(SMSTemplateType.SMS_BIRTHDAY_REMIND_MANAGE);

                                }
                                else if (pRt.pTranType == "BIRTHDAY_REMIND_CLIENTSMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_BIRTHDAY_REMIND_CLIENT;
                                    _smsTemplateType = SMSTemplateType.SMS_BIRTHDAY_REMIND_CLIENT;
                                    _smsRecipientType = RecipientType.AGENT;
                                }
                                _smsType = SMSTemplateType.SMS_BIRTHDAY;
                                _smsEbolaKey = "SMS";
                                _smsDataObj = _SMSBirthDayRemind;
                                break;
                            case SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN;
                                _smsType = SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _lang = "zh-TW";
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.MANAGEMENT;
                                    _smsDataObj = pRt.pData;
                                }
                                break;
                            #endregion
                            case SMSTemplateType.SMS_WELCOME:
                                #region SMS_WELCOME
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_WELCOME.ToString()) {
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _isEnable_SMS_Welcome_V2 = _dc.GetSysTable_ByItemCode_SMS("IS_ENABLE_SMS_WELCOME_V2").Select(s => s.wValue).FirstOrDefault() ?? "N";
                                Share.Models.SMS.SMSAgentWelcomeModel _SMSAgent = new Share.Models.SMS.SMSAgentWelcomeModel();
                                AcsUtils.CopyClassProperties(_agent, _SMSAgent);
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "AGENT";
                                _smsEbolaTemplateType = TemplateType.SMS_WELCOME;
                                _smsTemplateType = SMSTemplateType.SMS_WELCOME;
                                _smsRecipientType = RecipientType.AGENT;
                                if (_isEnable_SMS_Welcome_V2 == "Y") {//2018-03-12 R#45388，OP#16177 新開戶及新會籍SMS的 新開戶訊息部分
                                    _smsTemplateType = SMSTemplateType.SMS_WELCOME_V2;
                                    _smsEbolaTemplateType = TemplateType.SMS_WELCOME_V2;
                                }
                                else {
                                    if (_agent.wAgentLevel == 3) {
                                        _smsTemplateType = SMSTemplateType.SMS_WELCOMELVL3;
                                        _smsEbolaTemplateType = TemplateType.SMS_WELCOMELVL3;
                                    }
                                    else if (_agent.wLineGrp == "X" || _agent.wLineGrp == "Z") {
                                        _smsTemplateType = SMSTemplateType.SMS_WELCOMEUNDERXZ;
                                        _smsRecipientType = RecipientType.AGENT_XZ;
                                        _smsEbolaTemplateType = TemplateType.SMS_WELCOMEUNDERXZ;
                                    }
                                    else {
                                        _smsTemplateType = SMSTemplateType.SMS_WELCOMEUNDER;
                                        _smsEbolaTemplateType = TemplateType.SMS_WELCOMEUNDER;
                                    }
                                    //_smsTemplateType = SMSTemplateType.SMS_WELCOME;
                                    //_smsRecipientType = RecipientType.AGENT_XZ;
                                }

                                _smsDataObj = _SMSAgent;
                                pRt.pRowID = _agent.RowID;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_WELCOME_UPAGENT_NOTICE:
                                #region SMS_WELCOME_UPAGENT_NOTICE
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_WELCOME.ToString()) {
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                SMSAgentWelcomeUpNoticeModel _smsAG = new SMSAgentWelcomeUpNoticeModel();
                                List<GetCompanyLineGrpResult> _compLineGrp = _dc.GetCompanyLineGrp().ToList();

                                _smsAG.wAgentCode_Display = _agent.wAgentCode_Display;
                                _smsAG.wAgentCName = _agent.wCName;
                                _smsAG.wAgentEName = _agent.wEName;
                                _smsAG.wCreateDate = _agent.wCreateDate;
                                _smsAG.wCompCName = _compLineGrp.Where(m => m.wCompNo == _agent.wCompNo && (string.IsNullOrEmpty(m.wLineGrp) || m.wLineGrp == _agent.wLineGrp) && string.IsNullOrEmpty(m.wExpireYearMth) && m.wHaveCounter == 1).OrderByDescending(o => o.wLineGrp).Select(s => s.wLineGrpCompCName).FirstOrDefault() ?? "";
                                _smsAG.wCompEName = _compLineGrp.Where(m => m.wCompNo == _agent.wCompNo && (string.IsNullOrEmpty(m.wLineGrp) || m.wLineGrp == _agent.wLineGrp) && string.IsNullOrEmpty(m.wExpireYearMth) && m.wHaveCounter == 1).OrderByDescending(o => o.wLineGrp).Select(s => s.wLineGrpCompEName).FirstOrDefault() ?? "";
                                _smsAG.wSex = _agent.wSex;
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "UPAGENT";
                                _smsEbolaTemplateType = TemplateType.SMS_WELCOME_UPAGENT_NOTICE;
                                _smsTemplateType = SMSTemplateType.SMS_WELCOME_UPAGENT_NOTICE;
                                _smsRecipientType = RecipientType.AGENT;

                                _smsDataObj = _smsAG;
                                pRt.pRowID = _agent.RowID;

                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(0, "", "", pRt.pAgentCodeIn, "", "", "", "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP" && q.wAgentCodeIn == _agent.wUpLvlAgentCodeIn)
                                    .OrderByDescending(q => q.wAgentLevel)
                                    .ToList();
                                _noUplevelFlow = false;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_WELCOME_LVL4TO9://2018-03-14 R#45510，OP#16177,新開戶及新會籍SMS,新開戶代理及股東下線（4-9層）
                                #region SMS_WELCOME_LVL4TO9
                                SMSAgentWelcomeLvl4To9Model _smsAgent = new SMSAgentWelcomeLvl4To9Model();
                                GetSMSWELCOME_LVL4TO9Result _smsWelcomeResult = _dc.GetSMSWELCOME_LVL4TO9(pRt.pAgentCodeIn).FirstOrDefault();
                                AcsUtils.CopyClassProperties(_smsWelcomeResult, _smsAgent);
                                _smsEbolaKey = "DownAgent";
                                _smsEbolaTemplateType = TemplateType.SMS_WELCOME_LVL4TO9;
                                _smsTemplateType = SMSTemplateType.SMS_WELCOME_LVL4TO9;
                                _smsRecipientType = RecipientType.MANAGEMENT;

                                _smsDataObj = _smsAgent;
                                break;
                            #endregion

                            case SMSTemplateType.SMS_TELB_WALLET_AGENT_ASSIGN_POINT://2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包
                                #region SMS_TELB_WALLET_AGENT_ASSIGN_POINT
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_CAPITAL.ToString()) {
                                _SMSTelebetWalletAgentAssignPoint = _dc.GetSMSTelebetWalletAgentAssignPoint(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSTelebetWalletAgentAssignPointModel>()).FirstOrDefault();

                                _agent = _dc.GetAgent_ByKey(_SMSTelebetWalletAgentAssignPoint.wAgentCodeIn).FirstOrDefault();
                                //_lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "AgentWallet";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_WALLET_AGENT_ASSIGN_POINT;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_WALLET_AGENT_ASSIGN_POINT;
                                _smsDataObj = _SMSTelebetWalletAgentAssignPoint;
                                break;
                            #endregion

                            case SMSTemplateType.SMS_TELB_WALLET_CUST_FUND_OUT://2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包
                                #region SMS_TELB_WALLET_CUST_FUND_OUT
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_CAPITAL.ToString()) {
                                _SMSTelebetWalletCustFundOut = _dc.GetSMSTelebetWalletCustFundOut(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSTelebetWalletCustFundOutModel>()).FirstOrDefault();

                                _agent = _dc.GetAgent_ByKey(_SMSTelebetWalletCustFundOut.wAgentCodeIn).FirstOrDefault();
                                //_lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang); 
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "AgentWallet";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_WALLET_CUST_FUND_OUT;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_WALLET_CUST_FUND_OUT;
                                _smsDataObj = _SMSTelebetWalletCustFundOut;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_EASYBET_SUNPEOPLEDAILY:
                                _EasyBetType = _dc.GetEasyBetDailySMSInfo(pRt.pDate).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSEasyBetDaily_TypeModel>()).ToList();
                                _EasyBetDaily.wDate = pRt.pDate;
                                _EasyBetDaily.wResultLst = _EasyBetType;

                                _smsEbolaTemplateType = TemplateType.SMS_EASYBET_SUNPEOPLEDAILY;
                                _smsTemplateType = SMSTemplateType.SMS_EASYBET_SUNPEOPLEDAILY;
                                _smsType = SMSTemplateType.SMS_EASYBET_SUNPEOPLEDAILY.ToString();
                                _smsRecipientType = RecipientType.MANAGEMENT;

                                _smsEbolaKey = "easybet";
                                _smsDataObj = _EasyBetDaily;
                                ManageSMSTypeList.Add(_smsType);
                                break;
                            case SMSTemplateType.SMS_AGENT_SPECIALCREATE://2018-07-23 OP#20576,會計開戶條件，特批開戶
                                #region SMS_AGENT_SPECIALCREATE
                                SMSAgentSpecialCreateModel _smsAgentSpecialCreate = new SMSAgentSpecialCreateModel();
                                GetSMSAgentSpecialCreateResult _smsAgentSpecialCreateResult = _dc.GetSMSAgentSpecialCreate(pRt.pAgentCodeIn).FirstOrDefault();
                                AcsUtils.CopyClassProperties(_smsAgentSpecialCreateResult, _smsAgentSpecialCreate);
                                _smsEbolaKey = "SpecialCreate";
                                _smsEbolaTemplateType = TemplateType.SMS_AGENT_SPECIALCREATE;
                                _smsTemplateType = SMSTemplateType.SMS_AGENT_SPECIALCREATE;
                                _smsRecipientType = RecipientType.MANAGEMENT;

                                _smsDataObj = _smsAgentSpecialCreate;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_AGENT_SPECIALCREATE_REMIND:
                                #region SMS_AGENT_SPECIALCREATE_REMIND
                                SMSAgentSpecialCreateRemindModel _smsAgentSpecialCreateRemind = new SMSAgentSpecialCreateRemindModel();
                                GetSMSAgentSpecialCreateRemindResult _smsAgentSpecialCreateRemindResult = _dc.GetSMSAgentSpecialCreateRemind(pRt.pAgentCodeIn, pRt.pRemindAgentType, pRt.pRemindType).FirstOrDefault();
                                AcsUtils.CopyClassProperties(_smsAgentSpecialCreateRemindResult, _smsAgentSpecialCreateRemind);

                                _agent = _dc.GetAgent_ByKey(pRt.pRemindAgentType == "UPLVLAGENT" ? _smsAgentSpecialCreateRemind.wUpLvlAgentCodeIn : _smsAgentSpecialCreateRemind.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "SpecialCreate";
                                _smsEbolaTemplateType = TemplateType.SMS_AGENT_SPECIALCREATE_REMIND;
                                _smsTemplateType = SMSTemplateType.SMS_AGENT_SPECIALCREATE_REMIND;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _smsAgentSpecialCreateRemind;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_AGENTTYPE:
                                #region SMS_AGENTTYPE
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_AGENTUPD.ToString()) {
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                var _agentExtupdate = _dc.GetAgentExtUpdate_byAgentCodeIn(pRt.pAgentCodeIn).FirstOrDefault();
                                GetUsr_ByRowIDResult _user = null;
                                if (pRt.pUpdBy != null && pRt.pUpdBy != 0) {
                                    _user = _dc.GetUsr_ByRowID(pRt.pUpdBy).FirstOrDefault();
                                }

                                //_agentDtl = 
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wUsrID = (_user == null) ? _agentExtupdate.wUsrID : _user.wUsrId;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wUpdByCName = _displayUserIdOnly ? "" : (_user == null) ? _agentExtupdate.wUsrCName : _user.wCName;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAuthByUsrId = string.Empty;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAuthByCName = string.Empty;

                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAgentCodeIn = pRt.pAgentCodeIn;
                                //GetAgentShareGrp有可能會查不到，比如修改授權卡和過數卡時
                                var agentTypeSharegrp = _dc.GetAgentShareGrp(pRt.pAgentCodeIn).FirstOrDefault();
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAgentLine = agentTypeSharegrp == null ? "" : agentTypeSharegrp.wAgentLine;
                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                //_SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(0, "", "", pRt.pAgentCodeIn, "", "", "").ToList();
                                //_SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();
                                //if (_agent.wType != "AGENT" || pRt.pSMSType == SMSTemplateType.SMS_AGENTTYPE) {
                                //    _noUplevelFlow = true;
                                //    if (pRt.pSMSType == SMSTemplateType.SMS_AGENTTYPE)
                                //        ManageSMSTypeList.Add(SMSTemplateType.SMS_AGENTTYPE.ToString());
                                //} else
                                //    _noUplevelFlow = false;
                                //AcsUtils.CopyClassProperties(_agent, _SMSAgent);
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "agentmodify";
                                _smsType = TemplateType.SMS_AGENTTYPE.ToString();
                                _smsEbolaTemplateType = TemplateType.SMS_AGENTTYPE;
                                _smsTemplateType = SMSTemplateType.SMS_AGENTTYPE;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = pRt.pAgentUpdateModel;
                                break;
                            #endregion

                            case SMSTemplateType.SMS_MDMONITORLST_AGENT_NOTSTANDARDCONTACT:
                            case SMSTemplateType.SMS_MDMONITORLST_AGENT_DINNERMEETING:
                            case SMSTemplateType.SMS_MDMONITORLST_PLAYER_DINNERMEETING:
                            case SMSTemplateType.SMS_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT:
                                switch (pRt.pSMSType) {
                                    case SMSTemplateType.SMS_MDMONITORLST_AGENT_NOTSTANDARDCONTACT:
                                        _smsEbolaTemplateType = TemplateType.SMS_MDMONITORLST_AGENT_NOTSTANDARDCONTACT;
                                        _smsDataObj = pRt.pSMSMDMonitorLstModel as SMSMDMonitorLstNotStandardContactModel;
                                        break;
                                    case SMSTemplateType.SMS_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT:
                                        _smsEbolaTemplateType = TemplateType.SMS_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT;
                                        _smsDataObj = pRt.pSMSMDMonitorLstModel as SMSMDMonitorLstNotStandardContactModel;
                                        break;
                                    case SMSTemplateType.SMS_MDMONITORLST_AGENT_DINNERMEETING:
                                        _smsEbolaTemplateType = TemplateType.SMS_MDMONITORLST_AGENT_DINNERMEETING;
                                        _smsDataObj = pRt.pSMSMDMonitorLstModel as SMSMDMonitorLstDinnerMeetingModel;
                                        break;
                                    case SMSTemplateType.SMS_MDMONITORLST_PLAYER_DINNERMEETING:
                                        _smsEbolaTemplateType = TemplateType.SMS_MDMONITORLST_PLAYER_DINNERMEETING;
                                        _smsDataObj = pRt.pSMSMDMonitorLstModel as SMSMDMonitorLstDinnerMeetingModel;
                                        break;
                                }

                                _smsTemplateType = pRt.pSMSType;
                                _smsType = pRt.pSMSType;
                                _smsRecipientType = RecipientType.MANAGEMENT;

                                _smsEbolaKey = "mdmon";
                                ManageSMSTypeList.Add(_smsType);

                                break;
                            case SMSTemplateType.SMS_VIP_BIRTHDAY:
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                if (pRt.pTranType == "VIP_BIRTHDAY_BOSSSMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_VIP_BIRTHDAY_BOSS;
                                    _smsTemplateType = SMSTemplateType.SMS_VIP_BIRTHDAY_BOSS;
                                    _smsRecipientType = RecipientType.MANAGEMENT;
                                }
                                else if (pRt.pTranType == "VIP_BIRTHDAY_MANAGESMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_VIP_BIRTHDAY_MANAGE;
                                    _smsTemplateType = SMSTemplateType.SMS_VIP_BIRTHDAY_MANAGE;
                                    _smsRecipientType = RecipientType.MANAGEMENT;

                                }
                                else if (pRt.pTranType == "VIP_BIRTHDAY_CLIENTSMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_VIP_BIRTHDAY_CLIENT;
                                    _smsTemplateType = SMSTemplateType.SMS_VIP_BIRTHDAY_CLIENT;
                                    _smsRecipientType = RecipientType.AGENT;

                                    if (!string.IsNullOrEmpty(pRt.pExtNo))
                                        _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = pRt.pExtNo });
                                }
                                _lang = "zh-TW";
                                _smsType = SMSTemplateType.SMS_VIP_BIRTHDAY;
                                _smsEbolaKey = "SMS";
                                _smsDataObj = pRt.pData;
                                break;
                            //OP#18743 [SUNPEOPLE] 提醒客戶生日訊息
                            case SMSTemplateType.SMS_BIRTHDAY_REMINDER_FOLLOW:
                                _smsTemplateType = pRt.pSMSType;
                                _smsType = pRt.pSMSType;
                                _smsEbolaTemplateType = TemplateType.SMS_BIRTHDAY_REMINDER_FOLLOW;
                                _smsRecipientType = RecipientType.MANAGEMENT;
                                _smsEbolaKey = "bdfollow";
                                ManageSMSTypeList.Add(_smsType);

                                //跟進組別/人員
                                _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), 0, pRt.pSMSBirthdayReminderModel.wAgentCodeIn, "DEVELOP", "N").ToList();
                                _agentFollowLst = _SMSAgentFollow.Select(s => s.CastWithPropertyNames<SMSAgentFollowModel>()).ToList();
                                pRt.pSMSBirthdayReminderModel.wSMSAgentFollowList = _agentFollowLst;

                                _smsDataObj = pRt.pSMSBirthdayReminderModel;
                                break;
                            case SMSTemplateType.SMS_CRM_PURCHASE_REMINDER:
                                _smsEbolaTemplateType = TemplateType.SMS_CRM_PURCHASE_REMINDER;
                                _smsTemplateType = SMSTemplateType.SMS_CRM_PURCHASE_REMINDER;
                                _smsType = SMSTemplateType.SMS_CRM_PURCHASE_REMINDER.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _lang = pRt.bLang;
                                    _smsEbolaKey = "SMS";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = pRt.pData;
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pExtNo });

                                }
                                break;
                            case SMSTemplateType.SMS_ROLLTRAN_EXPIRED_HOLD:
                                List<GetSMSAgentAuth_BOSSResult> _SMSAgentAuthBoss = new List<GetSMSAgentAuth_BOSSResult>();
                                List<SMSAgentAuthModel> _agentAuthLst = new List<SMSAgentAuthModel>();
                                SMSRollTranExpiredHoldModel _SMSRollTranExpiredHoldModel = (Share.Models.SMS.SMSRollTranExpiredHoldModel)pRt.pData;// _dc.GetSMSRollTranHoldExpired(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSRollTranExpiredHoldModel>()).FirstOrDefault();
                                _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _SMSRollTranExpiredHoldModel.wAgentCodeIn, "", "N").ToList();
                                _SMSAgentAuthBoss = _dc.GetSMSAgentAuth_BOSS(pRt.pRowID, "MDBOSS", "ROLLTRAN").ToList();
                                //_SMSRollTranExpiredHoldModel
                                pRt.pAgentCodeIn = _SMSRollTranExpiredHoldModel.wAgentCodeIn;
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _agentFollowLst = _SMSAgentFollow.Select(s => s.CastWithPropertyNames<SMSAgentFollowModel>()).ToList();
                                _SMSRollTranExpiredHoldModel.wSMSAgentFollowList = _agentFollowLst;
                                _agentAuthLst = _SMSAgentAuthBoss.Select(s => s.CastWithPropertyNames<SMSAgentAuthModel>()).ToList();
                                _SMSRollTranExpiredHoldModel.wSMSAgentAuthLst = _agentAuthLst;
                                pRt.pCageCName = _SMSRollTranExpiredHoldModel.wLineGrpCompCName;
                                pRt.pCageEName = _SMSRollTranExpiredHoldModel.wLineGrpCompEName;

                                _smsEbolaKey = "HOLD";
                                _smsDataObj = _SMSRollTranExpiredHoldModel;
                                _smsEbolaTemplateType = TemplateType.SMS_ROLLTRAN_EXPIRED_HOLD;
                                _smsType = SMSTemplateType.SMS_ROLLTRAN_EXPIRED_HOLD;
                                _smsTemplateType = SMSTemplateType.SMS_ROLLTRAN_EXPIRED_HOLD;
                                _smsRecipientType = RecipientType.MANAGEMENT;

                                ManageSMSTypeList.Add(_smsType);
                                break;
                            case SMSTemplateType.SMS_SCMV3_TELB_STARTBET:
                                #region SMS_SCMV3_TELB_STARTBET

                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_STARTBET;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_STARTBET;

                                SMSSCMv3StartTeleBettingModel _SMSSCMv3StartTeleBettingModel = new SMSSCMv3StartTeleBettingModel() {
                                    wTelbCustomerID = _telbCust.wTelbCustomerNumID,//登入名稱改為數字顯示
                                    wCustName = (!string.IsNullOrEmpty(_telbCust.wCustCName)) ? _telbCust.wCustCName : (!string.IsNullOrEmpty(_telbCust.wCustEName)) ? _telbCust.wCustEName : (!string.IsNullOrEmpty(_telbCust.wNickName)) ? _telbCust.wNickName : "",
                                    wCapitalAmt = pRt.wCapitalAmt,
                                    wGunner = pRt.wGunner
                                };

                                _smsDataObj = _SMSSCMv3StartTeleBettingModel;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_NEWCUSTOMER:
                                #region SMS_SCMV3_TELB_NEWCUSTOMER
                                GetTelbCustomer_ByRowIDResult _upLvCust = new GetTelbCustomer_ByRowIDResult();
                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                if (_telbCust.wUpLvlCustomerRid != 0) {
                                    _upLvCust = _dc.GetTelbCustomer_ByRowID(_telbCust.wUpLvlCustomerRid).FirstOrDefault();
                                    _telbCust.wAgentCode = _upLvCust.wTelbCustomerID;
                                    _telbCust.wAgentCode_Display = _upLvCust.wTelbCustomerID;
                                    _telbCust.wAgentCName = _upLvCust.wCustCName;
                                    _telbCust.wAgentEName = _upLvCust.wCustEName;
                                    _lang = LanguageUtils.CountryCodeToLangCode(_upLvCust.wTelbWrittenLang);
                                    _upLvCustWrittenLang = _upLvCust.wTelbWrittenLang;
                                    _isUpLvCust = true;
                                }
                                else {
                                    _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                }
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_NEWCUSTOMER;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_NEWCUSTOMER;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;

                                _telbCust.wTelbPassword = _symCrpt.Decrypt(_telbCust.wTelbPw ?? "");

                                switch (_telbCust.wPlatform) {
                                    case "SCM":
                                        _telbCust.wWebsite = _SCMv3WebSite;
                                        break;
                                    case "SCDN":
                                        _telbCust.wWebsite = _SCDNv3WebSite;
                                        break;
                                    case "SCPP":
                                        _telbCust.wWebsite = _SCPPv3WebSite;
                                        break;
                                    default:
                                        _telbCust.wWebsite = _SCMv3WebSite;
                                        break;
                                }


                                //Special handle game operator sms customer id show game operator id 
                                if (!string.IsNullOrEmpty(_telbCust.wGameOpUserId)) {
                                    _telbCust.wTelbCustomerNumID = _telbCust.wGameOpUserId;
                                    if (_telbCust.wAgentCode_Old == _telb_LuckyStar_AgentCode || _telbCust.wAgentCode == _telb_LuckyStar_AgentCode) {
                                        _telbCust.wWebsite = _magWebSite;
                                    }
                                    else if (_telbCust.wAgentCode_Old == _telb_Elite_AgentCode || _telbCust.wAgentCode == _telb_Elite_AgentCode) {
                                        _telbCust.wWebsite = _ELTWebSite;
                                    }
                                    else if (_telbCust.wAgentCode_Old == _telb_JD_AgentCode || _telbCust.wAgentCode == _telb_JD_AgentCode) {
                                        _telbCust.wWebsite = _JDWebSite;
                                    }
                                }
                                _smsDataObj = _telbCust;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_RESENDPW:
                                #region SMS_SCMV3_TELB_RESENDPW
                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_RESENDPW;
                                _smsRecipientType = RecipientType.CUSTOMER;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_RESENDPW;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;

                                _telbCust.wTelbPassword = _symCrpt.Decrypt(_telbCust.wTelbPw ?? "");
                                switch (_telbCust.wPlatform) {
                                    case "SCM":
                                        _telbCust.wWebsite = _SCMv3WebSite;
                                        break;
                                    case "SCDN":
                                        _telbCust.wWebsite = _SCDNv3WebSite;
                                        break;
                                    case "SCPP":
                                        _telbCust.wWebsite = _SCPPv3WebSite;
                                        break;
                                    default:
                                        _telbCust.wWebsite = _SCMv3WebSite;
                                        break;
                                }

                                //Special handle game operator sms customer id show game operator id 
                                if (!string.IsNullOrEmpty(_telbCust.wGameOpUserId)) {
                                    _telbCust.wTelbCustomerNumID = _telbCust.wGameOpUserId;
                                }

                                _smsDataObj = _telbCust;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_RESETPW:
                                #region SMS_SCMV3_TELB_RESETPW
                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_RESETPW;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_RESETPW;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;

                                _telbCust.wTelbPassword = _symCrpt.Decrypt(_telbCust.wTelbPw ?? "");

                                switch (_telbCust.wPlatform) {
                                    case "SCM":
                                        _telbCust.wWebsite = _SCMv3WebSite;
                                        break;
                                    case "SCDN":
                                        _telbCust.wWebsite = _SCDNv3WebSite;
                                        break;
                                    case "SCPP":
                                        _telbCust.wWebsite = _SCPPv3WebSite;
                                        break;
                                    default:
                                        _telbCust.wWebsite = _SCMv3WebSite;
                                        break;
                                }

                                if (!string.IsNullOrEmpty(_telbCust.wGameOpUserId)) {
                                    _telbCust.wTelbCustomerNumID = _telbCust.wGameOpUserId;
                                    if (_telbCust.wAgentCode_Old == _telb_LuckyStar_AgentCode || _telbCust.wAgentCode == _telb_LuckyStar_AgentCode) {
                                        _telbCust.wWebsite = _magWebSite;
                                    }
                                    else if (_telbCust.wAgentCode_Old == _telb_Elite_AgentCode || _telbCust.wAgentCode == _telb_Elite_AgentCode) {
                                        _telbCust.wWebsite = _ELTWebSite;
                                    }
                                    else if (_telbCust.wAgentCode_Old == _telb_JD_AgentCode || _telbCust.wAgentCode == _telb_JD_AgentCode) {
                                        _telbCust.wWebsite = _JDWebSite;
                                    }
                                }
                                _smsDataObj = _telbCust;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_AGENT_WEBPW:
                                #region SMS_SCMV3_TELB_AGENT_WEBPW
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                SCMv3_GetSMSTelbAgentWebPwResult _SCMv3_GetSMSTelbAgentWebPwResult = _dc.SCMv3_GetSMSTelbAgentWebPw(pRt.pAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "vwAgent";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_AGENT_WEBPW;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_AGENT_WEBPW;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSaltAgentWebPassword;
                                _SCMv3_GetSMSTelbAgentWebPwResult.wAgentLoginPW = _symCrpt.Decrypt(_SCMv3_GetSMSTelbAgentWebPwResult.wWebPassword ?? "");
                                _smsDataObj = _SCMv3_GetSMSTelbAgentWebPwResult;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_AGENT_RESET_WEBPW:
                                #region SMS_SCMV3_TELB_AGENT_RESET_WEBPW
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                AgentModel _agentModel = _agent.CastWithPropertyNames<Share.Models.SMS.AgentModel>();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "vwAgent";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_AGENT_RESET_WEBPW;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_AGENT_RESET_WEBPW;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSaltAgentWebPassword;
                                _agentModel.wAgentLoginPW = _symCrpt.Decrypt(_agentModel.wWebPassword ?? "");
                                _smsDataObj = _agentModel;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_CRM_DEPTRESPROOM:
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                if (pRt.pTranType == "DEPTRESPROOM_CL2SMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_CRM_DEPTRESPROOM_CL2;
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_DEPTRESPROOM_CL2;
                                    _smsRecipientType = RecipientType.MANAGEMENT;
                                }
                                else if (pRt.pTranType == "DEPTRESPROOM_CL3SMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_CRM_DEPTRESPROOM_CL3;
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_DEPTRESPROOM_CL3;
                                    _smsRecipientType = RecipientType.MANAGEMENT;
                                    _agent.wAgentLevel = 0;
                                    if (!string.IsNullOrEmpty(pRt.pExtNo))
                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                            wLang = _lang,
                                            wTelNo = pRt.pExtNo,
                                            wSMSGrp = "",
                                            wIsIntApp = 'N',
                                            wIsSunPeople = 'N',
                                            wIsUOApp = 'N',
                                            wIsUOSMS = 'N',
                                            wIsSunPeopleID = 'A'
                                        });
                                }
                                else if (pRt.pTranType == "DEPTRESPROOM_CSAHCSMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_CRM_DEPTRESPROOM_CSAHC;
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_DEPTRESPROOM_CSAHC;
                                    _smsRecipientType = RecipientType.MANAGEMENT;
                                    _agent.wAgentLevel = 0;
                                    if (!string.IsNullOrEmpty(pRt.pExtNo))
                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                            wLang = _lang,
                                            wTelNo = pRt.pExtNo,
                                            wSMSGrp = "",
                                            wIsIntApp = 'N',
                                            wIsSunPeople = 'N',
                                            wIsUOApp = 'N',
                                            wIsUOSMS = 'N',
                                            wIsSunPeopleID = 'A'
                                        });
                                }
                                _lang = "zh-TW";
                                _smsType = SMSTemplateType.SMS_CRM_DEPTRESPROOM;
                                _smsEbolaKey = "SMS";
                                _smsDataObj = pRt.pData;
                                break;
                            case SMSTemplateType.SMS_SCMV3_TELB_EXIT:
                                #region SMS_SCMV3_TELB_EXIT
                                SCMv3_GetSMSTelbExitResult _telbExitResult = _dc.SCMv3_GetSMSTelbExit(pRt.pRowID).FirstOrDefault();
                                _telbCust = _dc.GetTelbCustomer_ByRowID(_telbExitResult.wCustomerRID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_EXIT;
                                _smsRecipientType = RecipientType.CUSTOMER;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_EXIT;
                                _telbCust.wCageCName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompCName ?? "").FirstOrDefault();
                                _telbCust.wCageEName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompEName ?? "").FirstOrDefault();

                                //Special handle game operator sms customer id show game operator id 

                                if (!string.IsNullOrEmpty(_telbCust.wGameOpUserId)) {
                                    _telbCust.wTelbCustomerNumID = _telbCust.wGameOpUserId;
                                    if (_telbCust.wAgentCode_Old == _telb_LuckyStar_AgentCode || _telbCust.wAgentCode == _telb_LuckyStar_AgentCode) {
                                        _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                        _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                    }
                                    else if (_telbCust.wAgentCode_Old == _telb_Elite_AgentCode || _telbCust.wAgentCode == _telb_Elite_AgentCode) {
                                        _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                        _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                    }
                                    else if (_telbCust.wAgentCode_Old == _telb_JD_AgentCode || _telbCust.wAgentCode == _telb_JD_AgentCode) {
                                        _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                        _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                    }
                                }

                                Share.Models.SMS.SMSTelBetStartModel _SMSTelBExit = _telbCust.CastWithPropertyNames<Share.Models.SMS.SMSTelBetStartModel>();
                                _SMSTelBExit.wCapitalAmt = _telbExitResult.wCapitalAmt;
                                _SMSTelBExit.wTableCheckOutAmt = _telbExitResult.wTableCheckOutAmt ?? 0;
                                _SMSTelBExit.wWinLossAmt = _telbExitResult.wWinLossAmt;
                                _SMSTelBExit.wTelbRolling = _telbExitResult.wRollingAmt;
                                if (_agent.wAgentCode_Old == "JJK9" && _telbCust.wIsTelbPremiumAcc == 'Y') {
                                    _SMSTelBExit.wShowRollingAmt = true;
                                }
                                else {
                                    _SMSTelBExit.wShowRollingAmt = false;
                                }
                                _smsDataObj = _SMSTelBExit;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT://R#54742, OP#23490, [API+SP] 電投戶口錢包(好E投買點)
                                #region SMS_SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT
                                SMSTelebetWalletAgentAssignPointModel _SCMv3_SMSTelebetWalletAgentAssignPoint = _dc.SCMv3_GetSMSTelebetWalletAgentAssignPoint(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSTelebetWalletAgentAssignPointModel>()).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_SCMv3_SMSTelebetWalletAgentAssignPoint.wAgentCodeIn).FirstOrDefault();
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "AgentWallet";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT;
                                _smsDataObj = _SCMv3_SMSTelebetWalletAgentAssignPoint;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_WALLET_CUST_FUND_OUT://2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包
                                #region SMS_SCMV3_TELB_WALLET_CUST_FUND_OUT
                                SMSTelebetWalletCustFundOutModel _SCMv3_SMSTelebetWalletCustFundOut = _dc.SCMv3_GetSMSTelebetWalletCustFundOut(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSTelebetWalletCustFundOutModel>()).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_SCMv3_SMSTelebetWalletCustFundOut.wAgentCodeIn).FirstOrDefault();
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "AgentWallet";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_WALLET_CUST_FUND_OUT;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_WALLET_CUST_FUND_OUT;
                                _smsDataObj = _SCMv3_SMSTelebetWalletCustFundOut;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_FUND_IN_FROM_EASYBET://R#54744, OP#23490, [API+SP] 好E投錢包至電投賬戶
                                #region SMS_SCMV3_TELB_FUND_IN_FROM_EASYBET
                                SCMv3_GetSMSTelebetFundInFromEasyBetResult _SCMv3_SMSTelebetFundInFromEasyBetResult = _dc.SCMv3_GetSMSTelebetFundInFromEasyBet(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_SCMv3_SMSTelebetFundInFromEasyBetResult.wAgentCodeIn).FirstOrDefault();
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "fund";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_FUND_IN_FROM_EASYBET;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_FUND_IN_FROM_EASYBET;
                                _smsDataObj = _SCMv3_SMSTelebetFundInFromEasyBetResult;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_AGENT_DAILY_SUM:
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_AGENT_DAILY_SUM;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_AGENT_DAILY_SUM;
                                _smsType = SMSTemplateType.SMS_SCMV3_TELB_AGENT_DAILY_SUM.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    //Get agent details
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();

                                    //Bind data model
                                    List<SCMv3_GetSMSTelebetAgentDailySumResult> _SCMv3TelbAgentDailySumLst = _dc.SCMv3_GetSMSTelebetAgentDailySum(pRt.pAgentCodeIn, pRt.pDate).ToList();
                                    SMSSCMv3TelbAgentDailySumModel _SCMv3TelbAgentDailySumDataHeader = _SCMv3TelbAgentDailySumLst.Select(s => s.CastWithPropertyNames<SMSSCMv3TelbAgentDailySumModel>()).FirstOrDefault();
                                    _SCMv3TelbAgentDailySumDataHeader.wDataList = _SCMv3TelbAgentDailySumLst.OrderBy(o => o.wTelebetCustNum)
                                                                                 .ThenBy(t => t.wCurrCode)
                                                                                 .ThenByDescending(t => t.wRatio)
                                                                                 .Select(s => s.CastWithPropertyNames<SMSSCMv3TelbAgentDailySumModel>()).ToList();

                                    _SCMv3TelbAgentDailySumDataHeader.wAgentWrittenLang = _agent.wWrittenLang;
                                    _SCMv3TelbAgentDailySumDataHeader.wDate = pRt.pDate;
                                    _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    _smsEbolaKey = "TelbDailySum";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _SCMv3TelbAgentDailySumDataHeader;
                                }
                                break;
                            //R#55392, OP#19874  ExchangeData加上Queue處理發SMS（Type為SMS_CAPITAL SMS_IOU||SMS_IOURTN SMS_BPLAY_SETTLEPROCESS SMS_CUSTSTORE SMS_SCMV3_CUSTSTORE為新加的內容)
                            case SMSTemplateType.SMS_CAPITAL:
                                #region SMS_CAPITAL
                                _SMSCapitalTran = _dc.GetSMSCapital(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCapitalTranModel>()).FirstOrDefault();

                                _agent = _dc.GetAgent_ByKey(_SMSCapitalTran.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "Capital";
                                _smsEbolaTemplateType = TemplateType.SMS_CAPITAL;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_CAPITAL;
                                _SMSCapitalTran.wWrittenLang = _agent.wWrittenLang;
                                _smsDataObj = _SMSCapitalTran;
                                switch (_SMSCapitalTran.wType) {
                                    case 'M':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_M.ToString();
                                        break;
                                    case 'H':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_H.ToString();
                                        break;
                                    case 'F':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_F.ToString();
                                        break;
                                    case 'C':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_C.ToString();
                                        break;
                                    case 'O':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_O.ToString();
                                        break;
                                    case 'S':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_S.ToString();
                                        break;
                                }

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSCapitalTran.wUsrId : (_SMSCapitalTran.wUsrId + " " + _SMSCapitalTran.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SMSCapitalTran.wAuthByUsrId : (_SMSCapitalTran.wAuthByUsrId + " " + _SMSCapitalTran.wAuthByCName);
                                break;
                            #endregion

                            case SMSTemplateType.SMS_IOU:
                            case SMSTemplateType.SMS_IOURTN:
                                #region SMS_IOU||SMS_IOURTN
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_IOU || pRt.pSMSType == SMSTemplateType.SMS_IOURTN) {
                                if (pRt.pSMSType == SMSTemplateType.SMS_IOURTN || pRt.wIsVoid == "Y") {
                                    _SMSIOUList = _dc.GetSMSIOU(pRt.pRowIDList.FirstOrDefault(), "").Where(q => q.wRollSource != "HOLD_STORE").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();

                                    string _iouReturn = "";
                                    foreach (long iouRtnRowID in pRt.pRowIDList) {
                                        _iouReturn = _iouReturn + "," + iouRtnRowID;
                                    }

                                    _SMSIOURefNo = _dc.GetSMSIOURefNo(_iouReturn, "").Where(q => q.wRollSource != "HOLD_STORE").ToList();
                                    string _IOURtnRef = "";
                                    string _IOURemark = "";
                                    foreach (GetSMSIOURefNoResult iouRtn in _SMSIOURefNo) {
                                        _IOURtnRef += iouRtn.wRefNo + "," + iouRtn.wAmount + "," + iouRtn.wPenaltyRtnAmount + "||";
                                        _IOURemark += string.IsNullOrEmpty(_IOURemark) ? iouRtn.wRemark : "\r\n" + iouRtn.wRemark;
                                    }
                                    if (_SMSIOUList.Count() > 0) {
                                        _SMSIOUResult = _SMSIOUList.FirstOrDefault();
                                        if (pRt.wIsVoid == "Y") {
                                            _SMSIOUResult.wIsVoid = "Y";
                                            _smsType = SMSTemplateType.SMS_IOU.ToString();
                                            pRt.pSMSType = SMSTemplateType.SMS_IOU;
                                        }
                                        if (_SMSIOUResult.wTranType.EndsWith("R")) {
                                            _smsType = SMSTemplateType.SMS_IOURTN.ToString();
                                            pRt.pSMSType = SMSTemplateType.SMS_IOURTN;
                                            _SMSIOUResult.wRecordCount = pRt.pRowIDList.Count;
                                            _SMSIOUResult.wRemarkStr = _IOURemark;
                                            _SMSIOUResult.wIOURtnStr = _IOURtnRef;
                                        }
                                    }
                                    else
                                        return _rtnSMSList;
                                }
                                else {
                                    _SMSIOUList = _dc.GetSMSIOU(pRt.pRowID, "").Where(q => q.wRollSource != "HOLD_STORE").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                                    if (_SMSIOUList.Count() > 0) {
                                        _SMSIOUResult = _SMSIOUList.FirstOrDefault();
                                    }
                                    else
                                        return _rtnSMSList;
                                }
                                _agentRelationLst = _dc.GetSMSAgentRelation_Display(_SMSIOUResult.wAgentCodeIn, 'N').ToList();
                                foreach (GetSMSAgentRelation_DisplayResult agentRelation in _agentRelationLst) {
                                    _SMSIOUResult.wAgentRelateStr += (string.IsNullOrEmpty(_SMSIOUResult.wAgentRelateStr) ? "" : ", ") + agentRelation.wAgentCode_Display;
                                }

                                _agentCreditLabelLst = _dc.GetSMSAgentCreditLabel(_SMSIOUResult.wAgentCodeIn).ToList();
                                foreach (GetSMSAgentCreditLabelResult agentCreditLabel in _agentCreditLabelLst) {
                                    _SMSIOUResult.wCreditLabelStr += "<" + agentCreditLabel.wTitle + "> ";
                                }

                                _SMSIOUResult.wIOULst = _dc.GetSMSCentreIOUAmount(pRt.pGuid, _SMSIOUResult.wAgentCodeIn, "", "HOLD_STORE").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCentreIOUAmountModel>()).ToList();
                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(pRt.pIOUCompNo, _SMSIOUResult.wIOUType, _SMSIOUResult.wType, pRt.pAgentCodeIn, pRt.pCurrCode, _SMSIOUResult.wBPlayRefNo, _SMSIOUResult.wRemark, "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();

                                _SMSIOUResult.wIsIOUV2 = "N";
                                if (_IS_SMS_IOU_V2 == "Y") {
                                    GetAgentSummaryCredit_UpLvl_V2Result _V2Result = _dc.GetAgentSummaryCredit_UpLvl_V2(_SMSIOUResult.wAgentCodeIn, 'N', 'A').Where(q => q.wIsDirectCreditAcc == 'Y').FirstOrDefault();
                                    _SMSIOUResult = SetSMSIOUV2(_SMSIOUResult, _V2Result);
                                }

                                _agent = _dc.GetAgent_ByKey(_SMSIOUResult.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _agent.wAgentCodeIn, "DEVELOP", "Y").ToList();
                                _agentFollowLst = _SMSAgentFollow.Select(s => s.CastWithPropertyNames<SMSAgentFollowModel>()).ToList();
                                _SMSIOUResult.wSMSAgentFollowList = _agentFollowLst;
                                _SMSIOUResult.wFlowCd = pRt.pFlowCd;
                                _smsEbolaKey = "iou";
                                _smsDataObj = _SMSIOUResult;
                                _smsEbolaTemplateType = TemplateType.SMS_IOU;
                                _smsTemplateType = SMSTemplateType.SMS_IOU;
                                _smsRecipientType = RecipientType.AGENT;
                                _noUplevelFlow = false;
                                if (!string.IsNullOrEmpty(_SMSIOUResult.wBPlayAgentPortionStr)) {
                                    ManageSMSTypeList.Add(SMSTemplateType.SMS_BPLAY_IOU.ToString());
                                }
                                _upLevelKey = "upiou";

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSIOUResult.wUsrId : (_SMSIOUResult.wUsrId + " " + _SMSIOUResult.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SMSIOUResult.wAuthByUsrId : (_SMSIOUResult.wAuthByUsrId + " " + _SMSIOUResult.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_IOURTN_FOREIGN:
                            case SMSTemplateType.SMS_IOURTN_OPERATE:
                            case SMSTemplateType.SMS_IOU_FOREIGN:
                            case SMSTemplateType.SMS_IOU_OPERATE:
                                #region SMS_IOURTN_FOREIGN||SMS_IOURTN_OPERATE||SMS_IOU_FOREIGN||SMS_IOU_OPERATE
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_IOURTN_FOREIGN.ToString() || pRt.pSMSType == SMSTemplateType.SMS_IOURTN_OPERATE.ToString()
                                //            || pRt.pSMSType == SMSTemplateType.SMS_IOU_FOREIGN.ToString() || pRt.pSMSType == SMSTemplateType.SMS_IOU_OPERATE.ToString()) {
                                _SMSIOUList = _dc.GetSMSIOU(pRt.pRowID, ((pRt.pSMSType == SMSTemplateType.SMS_IOU_FOREIGN || (pRt.pSMSType == SMSTemplateType.SMS_IOURTN_FOREIGN)) ? "F" : "Y")).Where(q => q.wRollSource != "HOLD_STORE")
                                                    .Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                                if (_SMSIOUList.Count() > 0)
                                    _SMSIOUResult = _SMSIOUList.FirstOrDefault();
                                else
                                    return _rtnSMSList;

                                if (string.IsNullOrEmpty(_SMSIOUResult.wTranType) == false && _SMSIOUResult.wTranType.EndsWith("R")) {
                                    if (pRt.pSMSType == SMSTemplateType.SMS_IOU_FOREIGN) {
                                        pRt.pSMSType = SMSTemplateType.SMS_IOURTN_FOREIGN;
                                    }
                                    else {
                                        pRt.pSMSType = SMSTemplateType.SMS_IOURTN_OPERATE;
                                    }

                                    //_SMSIOUList = _dc.GetSMSIOU(pRt.pRowIDList.FirstOrDefault(), "").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                                    string _iouReturn = "";
                                    foreach (long iouRtnRowID in pRt.pRowIDList) {
                                        _iouReturn = _iouReturn + "," + iouRtnRowID;
                                    }

                                    _SMSIOURefNo = _dc.GetSMSIOURefNo(_iouReturn, "F").Where(q => q.wRollSource != "HOLD_STORE").ToList();
                                    string _IOURtnRef = "";
                                    foreach (GetSMSIOURefNoResult iouRtn in _SMSIOURefNo) {
                                        _IOURtnRef += iouRtn.wRefNo + "," + iouRtn.wAmount + "," + iouRtn.wPenaltyRtnAmount + "||";
                                    }

                                    _SMSIOUResult = _SMSIOUList.FirstOrDefault();
                                    _SMSIOUResult.wRecordCount = pRt.pRowIDList.Count;
                                    _SMSIOUResult.wIOURtnStr = _IOURtnRef;
                                }
                                if (pRt.wIsVoid == "Y") {
                                    _SMSIOUResult.wIsVoid = "Y";

                                }
                                _agentRelationLst = _dc.GetSMSAgentRelation_Display(_SMSIOUResult.wAgentCodeIn, 'N').ToList();
                                foreach (GetSMSAgentRelation_DisplayResult agentRelation in _agentRelationLst) {
                                    _SMSIOUResult.wAgentRelateStr += (string.IsNullOrEmpty(_SMSIOUResult.wAgentRelateStr) ? "" : ", ") + agentRelation.wAgentCode_Display;
                                }

                                _agentCreditLabelLst = _dc.GetSMSAgentCreditLabel(_SMSIOUResult.wAgentCodeIn).ToList();
                                foreach (GetSMSAgentCreditLabelResult agentCreditLabel in _agentCreditLabelLst) {
                                    _SMSIOUResult.wCreditLabelStr += "<" + agentCreditLabel.wTitle + "> ";
                                }

                                _SMSIOUResult.wIOULst = _dc.GetSMSCentreIOUAmount(pRt.pGuid, _SMSIOUResult.wAgentCodeIn, "", "HOLD_STORE").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCentreIOUAmountModel>()).ToList();

                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(_SMSIOUResult.wCompNo, _SMSIOUResult.wIOUType, _SMSIOUResult.wType, _SMSIOUResult.wAgentCodeIn, _SMSIOUResult.wCurrCode.ToString(), _SMSIOUResult.wBPlayRefNo, _SMSIOUResult.wRemark, "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();

                                _agent = _dc.GetAgent_ByKey(_SMSIOUResult.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                _agentFollowLst = _SMSAgentFollow.Select(s => s.CastWithPropertyNames<SMSAgentFollowModel>()).ToList();
                                _SMSIOUResult.wSMSAgentFollowList = _agentFollowLst;

                                _SMSIOUResult.wIsIOUV2 = "N";
                                if (_IS_SMS_IOU_V2 == "Y") {
                                    GetAgentSummaryCredit_UpLvl_V2Result _V2Result = _dc.GetAgentSummaryCredit_UpLvl_V2(_SMSIOUResult.wAgentCodeIn, 'N', 'A').FirstOrDefault();
                                    _SMSIOUResult = SetSMSIOUV2(_SMSIOUResult, _V2Result);
                                }

                                _smsEbolaKey = "iou";
                                _smsDataObj = _SMSIOUResult;
                                _smsEbolaTemplateType = TemplateType.SMS_IOU;
                                _smsTemplateType = SMSTemplateType.SMS_IOU;
                                _smsRecipientType = RecipientType.AGENT;
                                _noUplevelFlow = false;

                                _upLevelKey = "upiou";

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSIOUResult.wUsrId : (_SMSIOUResult.wUsrId + " " + _SMSIOUResult.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SMSIOUResult.wAuthByUsrId : (_SMSIOUResult.wAuthByUsrId + " " + _SMSIOUResult.wAuthByCName);
                                break;
                            #endregion

                            case SMSTemplateType.SMS_BPLAY_SETTLEPROCESS:
                                #region BPlay Settle Store Chip
                                _ttlAmt = 0;
                                if (pRt.pRowIDList != null) {
                                    foreach (long RowID in pRt.pRowIDList) {
                                        _ChipTranStore = _dc.GetSMSChip(RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                        if (_ChipTranStore.wTranType == "CS")
                                            _ttlAmt += _ChipTranStore.wTtlCashChip;
                                        else
                                            _ttlAmt -= _ChipTranStore.wTtlCashChip;
                                    }
                                }
                                else {
                                    _ChipTranStore = _dc.GetSMSChip(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                    _ttlAmt += _ChipTranStore.wTtlCashChip;
                                }
                                _ChipTranStore.wTtlCashChip = _ttlAmt;
                                if (_ttlAmt > 0)
                                    _ChipTranStore.wTranType = "CS";
                                else
                                    _ChipTranStore.wTranType = "CR";
                                _ChipTranStore.wIOULst = _dc.GetSMSCentreIOUAmount(pRt.pGuid, _ChipTranStore.wAgentCodeIn, "", "").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCentreIOUAmountModel>()).ToList();

                                _ChipTranStore.wHoldStoreAmt = 0;
                                List<GetSMSBPlaySettleHoldStoreResult> holdStoreData = new List<GetSMSBPlaySettleHoldStoreResult>();
                                holdStoreData = _dc.GetSMSBPlaySettleHoldStore(pRt.pGuid, _ChipTranStore.wAgentCodeIn).ToList();
                                foreach (GetSMSBPlaySettleHoldStoreResult data in holdStoreData) {
                                    _ChipTranStore.wHoldStoreAmt += data.wAmount;
                                }

                                _BPlaySettle = _dc.GetSMSBPlaySettle(pRt.pGuid, _ChipTranStore.wAgentCodeIn).FirstOrDefault();
                                if (_BPlaySettle != null) {
                                    _ChipTranStore.wCapital = (decimal)_BPlaySettle.wCapital;
                                    _ChipTranStore.wWinLoss = (decimal)_BPlaySettle.wWinLoss;
                                    _ChipTranStore.wBPlayCurrCode = _BPlaySettle.wCurrCode;
                                    _ChipTranStore.wSettleCurrCode = _BPlaySettle.wSettleCurrCode ?? "";
                                    _ChipTranStore.wSettleRealWinLoss = _BPlaySettle.wSettleRealWinLoss ?? 0;
                                    _ChipTranStore.wRolling = _BPlaySettle.wRolling ?? 0;
                                    _ChipTranStore.wCapitalTips = _BPlaySettle.wCapitalTips ?? 0;
                                    _ChipTranStore.wCustCommission = _BPlaySettle.wCustCommission ?? 0;
                                    _ChipTranStore.wAuthByUsrId = _BPlaySettle.wAuthByUsrId;
                                    _ChipTranStore.wAuthByCName = _BPlaySettle.wAuthByCName;
                                }

                                _smsEbolaTemplateType = TemplateType.SMS_BPLAY_SETTLEPROCESS;
                                _smsTemplateType = SMSTemplateType.SMS_BPLAY_SETTLEPROCESS;
                                _smsType = SMSTemplateType.SMS_STORE.ToString();

                                _agent = _dc.GetAgent_ByKey(_ChipTranStore.wAgentCodeIn).FirstOrDefault();
                                _ChipTranStore.wWrittenLang = _agent.wWrittenLang;
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "store";
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _ChipTranStore;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _ChipTranStore.wUsrId : (_ChipTranStore.wUsrId + " " + _ChipTranStore.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _ChipTranStore.wAuthByUsrId : (_ChipTranStore.wAuthByUsrId + " " + _ChipTranStore.wAuthByCName);
                                break;
                            #endregion

                            case SMSTemplateType.SMS_CUSTSTORE:
                                #region SMS_CUSTSTORE
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_CUSTSTORE.ToString()) {
                                _CustChipTranStore = _dc.GetSMSCustChip(pRt.pRowID).FirstOrDefault();

                                _agent = _dc.GetAgent_ByKey(_CustChipTranStore.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                //GetCustomer_ByRowIDResult _cust = _dc.GetCustomer_ByRowID(_CustChipTranStore.wCustomerRid).FirstOrDefault();
                                _telbCust = _dc.GetTelbCustomer_ByRowID(_CustChipTranStore.wCustomerRid).FirstOrDefault();
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                //_SMSTelDtl.Add(new eSMSTelDtl { wLang = _cust.wTelbWrittenLang, wTelNo = _cust.wTelbSMS });
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "custstore";
                                _smsEbolaTemplateType = TemplateType.SMS_CUSTSTORE;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_CUSTSTORE;
                                _smsDataObj = _CustChipTranStore;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _CustChipTranStore.wUsrID : (_CustChipTranStore.wUsrID + " " + _CustChipTranStore.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _CustChipTranStore.wAuthByUsrId : (_CustChipTranStore.wAuthByUsrId + " " + _CustChipTranStore.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_CUSTSTORE:
                                #region SMS_SCMV3_CUSTSTORE
                                _CustChipTranStore = _dc.GetSMSCustChip(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_CustChipTranStore.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _telbCust = _dc.GetTelbCustomer_ByRowID(_CustChipTranStore.wCustomerRid).FirstOrDefault();
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "custstore";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_CUSTSTORE;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_CUSTSTORE;
                                _smsDataObj = _CustChipTranStore;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _CustChipTranStore.wUsrID : (_CustChipTranStore.wUsrID + " " + _CustChipTranStore.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _CustChipTranStore.wAuthByUsrId : (_CustChipTranStore.wAuthByUsrId + " " + _CustChipTranStore.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_EASYBET_AGENT_DAILY:
                                #region SMS_SCMV3_EASYBET_AGENT_DAILY
                                SMSSCMv3EasyBetAgentDailyModel _SCMv3EasyBetAgentDaily = _dc.SCMv3_GetSMSEasyBetAgentDailyInfo(pRt.pAgentCodeIn, pRt.pDate).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSSCMv3EasyBetAgentDailyModel>()).FirstOrDefault();
                                List<SMSSCMv3EasyBetAgentDaily_CustModel> _SCMv3EasyBetCust = _dc.SCMv3_GetSMSEasyBetAgentDailyCustLst(pRt.pAgentCodeIn, pRt.pDate).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSSCMv3EasyBetAgentDaily_CustModel>()).ToList();
                                _SCMv3EasyBetAgentDaily.wDate = pRt.pDate;
                                _SCMv3EasyBetAgentDaily.wCustLst = _SCMv3EasyBetCust;

                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_EASYBET_AGENT_DAILY;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_EASYBET_AGENT_DAILY;
                                _smsType = SMSTemplateType.SMS_SCMV3_EASYBET_AGENT_DAILY.ToString();

                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                    _SCMv3EasyBetAgentDaily.wWrittenLang = _agent.wWrittenLang;
                                    _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    _smsEbolaKey = "easybet";
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _SCMv3EasyBetAgentDaily;
                                }
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_EASYBET_SUNPEOPLE_DAILY:
                                SMSSCMv3EasyBetSunPeopleDailyModel _SCMv3EasyBetSunPeopleDaily = new SMSSCMv3EasyBetSunPeopleDailyModel();
                                List<SMSSCMv3EasyBetSunPeopleDaily_TypeModel> _SCMv3EasyBetSunPeopleDaily_Type = _dc.SCMv3_GetSMSEasyBetSunPeopleDailyInfo(pRt.pDate).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSSCMv3EasyBetSunPeopleDaily_TypeModel>()).ToList();
                                _SCMv3EasyBetSunPeopleDaily.wDate = pRt.pDate;
                                _SCMv3EasyBetSunPeopleDaily.wResultLst = _SCMv3EasyBetSunPeopleDaily_Type;

                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_EASYBET_SUNPEOPLE_DAILY;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_EASYBET_SUNPEOPLE_DAILY;
                                _smsType = SMSTemplateType.SMS_SCMV3_EASYBET_SUNPEOPLE_DAILY.ToString();
                                _smsRecipientType = RecipientType.MANAGEMENT;

                                _smsEbolaKey = "easybet";
                                _smsDataObj = _SCMv3EasyBetSunPeopleDaily;
                                ManageSMSTypeList.Add(_smsType);
                                break;
                            case SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT://R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(買點)
                                #region SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT
                                SMSSCMv3SunPeopleEasyBetAssignPointModel _SCMv3_SMSSunPeopleEasyBetAssignPoint = _dc.SCMv3_GetSMSSunPeopleEasyBetAssignPoint(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSSCMv3SunPeopleEasyBetAssignPointModel>()).FirstOrDefault();

                                _SMSAgentIdentityLst = _dc.GetSMSAgentIdentityLst(pRt.pAgentCodeIn, 0).Where(m => m.wValue == "Y").ToList();

                                _identityStr = "";
                                foreach (GetSMSAgentIdentityLstResult identityLst in _SMSAgentIdentityLst) {
                                    _identityStr += (_identityStr == "" ? "" : " ") + "[" + identityLst.wTitle + "]";
                                }
                                _SCMv3_SMSSunPeopleEasyBetAssignPoint.wAgentIdentityLstStr = _identityStr;

                                _agent = _dc.GetAgent_ByKey(_SCMv3_SMSSunPeopleEasyBetAssignPoint.wAgentCodeIn).FirstOrDefault();
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "AgentWallet";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT;
                                _smsRecipientType = RecipientType.MANAGEMENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT;
                                _smsDataObj = _SCMv3_SMSSunPeopleEasyBetAssignPoint;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT://R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(買點)
                                #region SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT
                                SMSSCMv3SunPeopleEasyBetFundOutModel _SCMv3_SMSSunPeopleEasyBetFundOut = _dc.SCMv3_GetSMSSunPeopleEasyBetFundOut(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSSCMv3SunPeopleEasyBetFundOutModel>()).FirstOrDefault();

                                _SMSAgentIdentityLst = _dc.GetSMSAgentIdentityLst(pRt.pAgentCodeIn, 0).Where(m => m.wValue == "Y").ToList();

                                _identityStr = "";
                                foreach (GetSMSAgentIdentityLstResult identityLst in _SMSAgentIdentityLst) {
                                    _identityStr += (_identityStr == "" ? "" : " ") + "[" + identityLst.wTitle + "]";
                                }
                                _SCMv3_SMSSunPeopleEasyBetFundOut.wAgentIdentityLstStr = _identityStr;

                                _agent = _dc.GetAgent_ByKey(_SCMv3_SMSSunPeopleEasyBetFundOut.wAgentCodeIn).FirstOrDefault();
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "AgentWallet";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT;
                                _smsRecipientType = RecipientType.MANAGEMENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT;
                                _smsDataObj = _SCMv3_SMSSunPeopleEasyBetFundOut;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELEBET_CHANGE_ZONE://R#55695, OP#23490, 轉場的入場/離場SMS
                                #region SMS_SCMV3_TELEBET_CHANGE_ZONE
                                SMSSCMv3TelebetChangeZoneModel _SCMv3_SMSTelebetChangeZone = _dc.SCMv3_GetSMSTelebetChangeZone(pRt.pRowID, pRt.pStatus, pRt.pTableName).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSSCMv3TelebetChangeZoneModel>()).FirstOrDefault();
                                pRt.pCompNo = _SCMv3_SMSTelebetChangeZone.wCompNo;
                                _agent = _dc.GetAgent_ByKey(_SCMv3_SMSTelebetChangeZone.wAgentCodeIn).FirstOrDefault();
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "ChangeZone";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELEBET_CHANGE_ZONE;
                                _smsRecipientType = RecipientType.MANAGEMENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELEBET_CHANGE_ZONE;
                                _smsDataObj = _SCMv3_SMSTelebetChangeZone;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY:
                                #region SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY
                                SCMv3_GetSMSMoreThanEightMillionDailyResult _SCMv3MoreThanEightMillionDaily = _dc.SCMv3_GetSMSMoreThanEightMillionDaily(pRt.pDate, pRt.pTranType).FirstOrDefault();

                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY;
                                _smsType = SMSTemplateType.SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY.ToString();
                                _smsRecipientType = RecipientType.MANAGEMENT;

                                _smsEbolaKey = "scmv3";
                                _smsDataObj = _SCMv3MoreThanEightMillionDaily;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_AGENTPROFILECREDITSET:
                                #region SMS_AGENTPROFILECONDITIONSET_CREDIT
                                GetSMSAgentProfileCreditSetResult _agentProfileConditionSetCredit = _dc.GetSMSAgentProfileCreditSet(pRt.pRowID, pRt.pStatus).FirstOrDefault();
                                _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _agentProfileConditionSetCredit.wShareAgentCodeIn, "", "Y").ToList();//發給股東的MD和VIP主跟進人
                                _smsEbolaTemplateType = TemplateType.SMS_AGENTPROFILECREDITSET;
                                _smsTemplateType = SMSTemplateType.SMS_AGENTPROFILECREDITSET;
                                _smsType = SMSTemplateType.SMS_AGENTPROFILECREDITSET.ToString();
                                _smsRecipientType = RecipientType.MANAGEMENT;

                                _smsEbolaKey = "AgentProfile";
                                _smsDataObj = _agentProfileConditionSetCredit;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY:
                                #region SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY
                                GetSMSAgentProfileConditionSetMarkerReturnDayResult _agentProfileConditionSetMarkerReturnDay = _dc.GetSMSAgentProfileConditionSetMarkerReturnDay(pRt.pRowID, pRt.pFromMarkerReturnDay, pRt.pToMarkerReturnDay, pRt.pYearMth).FirstOrDefault();
                                _smsEbolaTemplateType = TemplateType.SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY;
                                _smsTemplateType = SMSTemplateType.SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY;
                                _smsType = SMSTemplateType.SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY.ToString();
                                _agent = _dc.GetAgent_ByKey(_agentProfileConditionSetMarkerReturnDay.wShareAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "AgentProfile";
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _agentProfileConditionSetMarkerReturnDay;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_AGENTACCOUNTTYPE_G:
                                #region SMS_AGENTACCOUNTTYPE_G
                                GetSMSAgentAccountType_GResult _agentAccountType_G = _dc.GetSMSAgentAccountType_G(pRt.pRowID).FirstOrDefault();
                                _agentAccountType_G.wIsSendVIPFollow = pRt.pIsSendVIPFollow;
                                _smsEbolaTemplateType = TemplateType.SMS_AGENTACCOUNTTYPE_G;
                                _smsTemplateType = SMSTemplateType.SMS_AGENTACCOUNTTYPE_G;
                                _smsType = SMSTemplateType.SMS_AGENTACCOUNTTYPE_G.ToString();
                                _smsRecipientType = RecipientType.MANAGEMENT;

                                if (pRt.pIsSendVIPFollow == "Y") {//單獨發給VIP的格式和MD,GROUPID不同
                                    _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _agentAccountType_G.wAgentCodeIn, "HOUSEKEEPER", "Y").ToList();//發給VIP主跟進人
                                }
                                else {
                                    _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _agentAccountType_G.wAgentCodeIn, "DEVELOP", "Y").ToList();//發給MD主跟進人
                                    if (!string.IsNullOrEmpty(_agentAccountType_G.wMDFollowStaffCName)) {//如果沒有的話，不需要發給GROUPID:=bw6d3
                                        ManageSMSTypeList.Add(_smsType);//發給GROUPID
                                    }
                                }

                                _smsEbolaKey = "AgentAccountType";
                                _smsDataObj = _agentAccountType_G;
                                break;
                                #endregion

                        }

                        #region set sms ebola

                        GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, _lang, ref _l1List, ref _l2List, ref _l3List);
                        _se.SetRules(_l1List, _l2List, _l3List);

                        #region Global

                        List<GetCompEnquiryTelResult> CompEnquiryTelLst = new List<GetCompEnquiryTelResult>();
                        string _globalKey = "Global";
                        _globalModel.wLineGrpCompCName = pRt.pCageCName;
                        _globalModel.wLineGrpCompEName = pRt.pCageEName;
                        CompEnquiryTelLst = _dc.GetCompEnquiryTel(pRt.pCompNo).ToList();

                        if (pRt.pSMSType == SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER)//#OP#19874
                        {
                            _globalModel.wEnquiryTel = _SpecialEnquiryTel;
                        }
                        else {
                            if (CompEnquiryTelLst.Count > 0) {
                                foreach (GetCompEnquiryTelResult enquiryTel in CompEnquiryTelLst) {
                                    _globalModel.wEnquiryTel += (string.IsNullOrEmpty(_globalModel.wEnquiryTel) ? "" : ",") + enquiryTel.wTel;
                                }
                            }
                            else
                                _globalModel.wEnquiryTel = "";
                        }

                        #endregion Global

                        switch (pRt.pSMSType) {
                            case SMSTemplateType.SMS_STORE:
                            case SMSTemplateType.SMS_MONTHLYINT:
                            case SMSTemplateType.SMS_CHIPI:
                            case SMSTemplateType.SMS_EASYBET_AGENTDAILY:
                            case SMSTemplateType.SMS_AGENT_FOLLOW_UPD:
                            case SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN:
                            case SMSTemplateType.SMS_WELCOME_LVL4TO9:
                            case SMSTemplateType.SMS_AGENT_SPECIALCREATE:
                            case SMSTemplateType.SMS_AGENTTYPE:
                            case SMSTemplateType.SMS_VIP_BIRTHDAY:
                            case SMSTemplateType.SMS_CRM_DEPTRESPROOM:
                            case SMSTemplateType.SMS_SCMV3_EASYBET_AGENT_DAILY:
                            case SMSTemplateType.SMS_SCMV3_TELEBET_CHANGE_ZONE:
                            case SMSTemplateType.SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY:
                            case SMSTemplateType.SMS_AGENTPROFILECREDITSET:
                            case SMSTemplateType.SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY:
                                ManageSMSTypeList.Add(_smsType);
                                break;
                        }

                        //OP#19874
                        //if (pRt.pSMSType != SMSTemplateType.SMS_CUSTWINLOSS_OPEN && pRt.pSMSType != SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP &&
                        //    pRt.pSMSType != SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF && pRt.pSMSType != SMSTemplateType.SMS_BECOMESHAREHOLDER &&
                        //    pRt.pSMSType != SMSTemplateType.SMS_TELB_AGENT_WALLET && pRt.pSMSType != SMSTemplateType.SMS_CHANGEPWD &&
                        //    pRt.pSMSType != SMSTemplateType.SMS_SCMV3_CUSTSTORE && pRt.pSMSType != SMSTemplateType.SMS_SCMV3_TELB_WALLET &&
                        //    pRt.pSMSType != SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP && pRt.pSMSType != SMSTemplateType.SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET)
                        //    ManageSMSTypeList.Add(_smsType);

                        _SMSEbola = new SMSEbola() {
                            Lang = _lang,//pRt.bLang,
                            TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                            RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                        };
                        List<SMSMessage> _smsMessage = new List<SMSMessage>();
                        //只發送Agent & Customer, 不發送上線
                        //包管理層
                        /*
                        使用 SetBeforeProcessSMS(_agent, _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, ref pMsg); 發送SMS
                        _rtnStrList[0] 系統顯示給職員用的中文MSG
                        _smsMessage 不同語言 的 MSG內容
                        _SMSTelDtl 不同電話使用 的 語言
                         */
                        string _CHN_Msg = "";
                        bool _isDirectlyInvolved = true;
                        #region 只發送Agent & Customer, 不發送上線

                        if (_noUplevelFlow) {
                            string _zhTW_Msg = "";
                            Share.Models.SMS.SMSLineIOUModel _trm = new SMSLineIOUModel();

                            _SMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                            _SMSEbola.Data.Add(_globalKey, _globalModel);
                            //_SMSEbola.Data.Add(_upLevelKey, _trm);

                            _trm.wIOUList = _SMSIOUList.Select(s => s.CastWithPropertyNames<SMSIOUModel>()).ToList();

                            //if (_dataHeader.wShowType == "BX") {
                            //    if (_trm.wIOUList.Where(w => w.wAgentCode == _dataHeader.wAgentCode).Any()) {
                            //        _trm.wIOUList.Where(w => w.wAgentCode == _dataHeader.wAgentCode).FirstOrDefault().wBPlayAgentPortionStr = "";
                            //    }
                            //}

                            _SMSEbola = _se.SMSEngineProcess(
                            _SMSEbola
                            , null);
                            _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);
                            if (_lang == "zh-TW")
                                _zhTW_Msg = _rtnStrList[0];
                            if (_agent.wWrittenLang == "CHN" || (_upLvCustWrittenLang == "CHN" && _isUpLvCust)) {
                                _CHN_Msg = ChineseConverter.Convert(_rtnStrList[0], ChineseConversionDirection.TraditionalToSimplified);
                                _smsMessage.Add(new SMSMessage { wLang = (_isUpLvCust ? _upLvCustWrittenLang : _agent.wWrittenLang), wMessage = _CHN_Msg });
                            }
                            else {
                                _smsMessage.Add(new SMSMessage { wLang = (_isUpLvCust ? _upLvCustWrittenLang : _agent.wWrittenLang), wMessage = _rtnStrList[0] });
                            }

                            //因為電投用發送客人,使用客人語言GEN MSG
                            if (pRt.pSMSType == SMSTemplateType.SMS_SCMV3_TELB_STARTBET || pRt.pSMSType == SMSTemplateType.SMS_SCMV3_TELB_RESENDPW
                                || pRt.pSMSType == SMSTemplateType.SMS_SCMV3_TELB_EXIT || pRt.pSMSType == SMSTemplateType.SMS_CUSTSTORE
                                || pRt.pSMSType == SMSTemplateType.SMS_SCMV3_CUSTSTORE) {
                                //Get 電投客人 的電話號碼
                                _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                                _UsrSMSTelList = _dc.GetUsrSMSTel("", _telbCust.RowID, __SMSUserType.Customer, "", _smsType).ToList();
                                foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _telbCust.wTelbWrittenLang, wTelNo = _telRecord.wTel });
                                }

                                if (_custlang != _lang) {
                                    GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, _custlang, ref _l1List, ref _l2List, ref _l3List);
                                    _se.SetRules(_l1List, _l2List, _l3List);
                                    SMSEbola _CustSMSEbola = new SMSEbola() {
                                        Lang = _custlang,//pRt.bLang,
                                        TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                        RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                    };
                                    _CustSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                    _CustSMSEbola.Data.Add(_globalKey, _globalModel);
                                    _CustSMSEbola = _se.SMSEngineProcess(
                                    _CustSMSEbola
                                    , null);
                                    _rtnStrList = new List<string>();
                                    _rtnStrList.Add(_CustSMSEbola.DebugStageList.Last().Content);
                                    if (_custlang == "zh-TW")
                                        _zhTW_Msg = _rtnStrList[0];
                                    if (_telbCust.wTelbWrittenLang == "CHN") {
                                        _CHN_Msg = ChineseConverter.Convert(_rtnStrList[0], ChineseConversionDirection.TraditionalToSimplified);
                                        _smsMessage.Add(new SMSMessage { wLang = _custWrittenLang, wMessage = _CHN_Msg });
                                    }
                                    else {
                                        _smsMessage.Add(new SMSMessage { wLang = _custWrittenLang, wMessage = _rtnStrList[0] });
                                    }
                                }
                            }

                            //如果戶口人語言不是中文, 沒有中文語言MSG, 要GEN 中文 系統顯示用, SET _rtnStrList[0] 為中文
                            if (_lang != "zh-TW" || _zhTW_Msg == "") {
                                if (pRt.pSMSType == SMSTemplateType.SMS_EXPDAILY_COMPLEX) {
                                    (_smsDataObj as Model.DailyExpModel).wWrittenLang = "HKG";
                                }
                                if (pRt.pSMSType == SMSTemplateType.SMS_EXPDAILY_V3) {
                                    (_smsDataObj as Model.DailyExpModelV3).wWrittenLang = "HKG";
                                }
                                //R#55392, OP#19874  ExchangeData加上Queue處理發SMS
                                if (pRt.pSMSType == SMSTemplateType.SMS_BPLAY_SETTLEPROCESS) {
                                    (_smsDataObj as ChipTranStoreModel).wWrittenLang = __Lang.HKG;
                                }

                                GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                _se.SetRules(_l1List, _l2List, _l3List);
                                _ReturnSMSEbola = new SMSEbola() {
                                    Lang = "zh-TW",//pRt.bLang,
                                    TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                    RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                };
                                //if(_smsDataObj.GetType())
                                var _wServiceCounterName = string.Empty;
                                var _wAgentCode = string.Empty;
                                if (pRt.pSMSType == SMSTemplateType.SMS_CRM_PURCHASE_REMINDER) {
                                    _wServiceCounterName = (_smsDataObj as GetSMSPurchase_ReminderResult).wServiceCounterName;
                                    _wAgentCode = (_smsDataObj as GetSMSPurchase_ReminderResult).wAgentCode;
                                    (_smsDataObj as GetSMSPurchase_ReminderResult).wServiceCounterName = (_smsDataObj as GetSMSPurchase_ReminderResult).wStoreWarehouse_TW;
                                    (_smsDataObj as GetSMSPurchase_ReminderResult).wAgentCode = _agent.wAgentCode;
                                }
                                _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);

                                _ReturnSMSEbola = _se.SMSEngineProcess(
                                _ReturnSMSEbola
                                , null);
                                _rtnStrList = new List<string>();
                                _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                _zhTW_Msg = _rtnStrList[0];

                                if (pRt.pSMSType == SMSTemplateType.SMS_CRM_PURCHASE_REMINDER) {
                                    (_smsDataObj as GetSMSPurchase_ReminderResult).wServiceCounterName = _wServiceCounterName;
                                    (_smsDataObj as GetSMSPurchase_ReminderResult).wAgentCode = _wAgentCode;
                                }
                            }
                            //發送給AGNET 及 CUSTOMER
                            if (pRt.pSMSType != SMSTemplateType.SMS_AGENTTRAN && pRt.pSMSType != SMSTemplateType.SMS_EASYBET_SUNPEOPLEDAILY &&
                                pRt.pSMSType != SMSTemplateType.SMS_IOUWARN_ONEDAYTOOVERDUE &&
                                pRt.pSMSType != SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN && pRt.pSMSType != SMSTemplateType.SMS_WELCOME_LVL4TO9 &&
                                pRt.pSMSType != SMSTemplateType.SMS_AGENT_SPECIALCREATE &&
                                _smsTemplateType != SMSTemplateType.SMS_VIP_BIRTHDAY_BOSS && _smsTemplateType != SMSTemplateType.SMS_VIP_BIRTHDAY_MANAGE &&
                                pRt.pSMSType != SMSTemplateType.SMS_BIRTHDAY_REMINDER_FOLLOW && _smsTemplateType != SMSTemplateType.SMS_CRM_DEPTRESPROOM_CL2 &&
                                pRt.pSMSType != SMSTemplateType.SMS_SCMV3_EASYBET_SUNPEOPLE_DAILY && pRt.pSMSType != SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT &&
                                pRt.pSMSType != SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT && pRt.pSMSType != SMSTemplateType.SMS_SCMV3_TELEBET_CHANGE_ZONE &&
                                pRt.pSMSType != SMSTemplateType.SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY && pRt.pSMSType != SMSTemplateType.SMS_AGENTPROFILECREDITSET &&
                                pRt.pSMSType != SMSTemplateType.SMS_AGENTACCOUNTTYPE_G) {
                                //  幸運星 - 電投客人不需要收AGENT 開戶SMS
                                if (!((_agent.wAgentCode_Old == _telb_LuckyStar_AgentCode || _agent.wAgentCode_Old == _telb_Elite_AgentCode || _agent.wAgentCode_Old == _telb_JD_AgentCode) && pRt.pSMSType == SMSTemplateType.SMS_SCMV3_TELB_NEWCUSTOMER)) {

                                    if (_isUpLvCust) {
                                        _UsrSMSTelList = _dc.GetUsrSMSTel("", _telbCust.wUpLvlCustomerRid, __SMSUserType.Customer, "", _smsType).ToList();
                                        foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                            _SMSTelDtl.Add(new eSMSTelDtl { wLang = _upLvCustWrittenLang, wTelNo = _telRecord.wTel });
                                        }
                                        SetBeforeProcessSMS(_agent, _zhTW_Msg, _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Customer, pRt.pPreviewMode, ref pMsg);
                                    }
                                    //SMS_SCMV3_TELB_RESENDPW || SMS_SCMV3_TELB_EXIT 只send 客人
                                    else if (pRt.pSMSType != SMSTemplateType.SMS_SCMV3_TELB_RESENDPW && pRt.pSMSType != SMSTemplateType.SMS_SCMV3_TELB_EXIT) {
                                        _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                                        if (_agent.wType != "AUTH") {
                                            _UsrSMSTelList = _dc.GetUsrSMSTel(_agent.wAgentCodeIn, 0, __SMSUserType.Agent, "", _smsType).ToList();
                                            if (pRt.pSMSType == SMSTemplateType.SMS_IOUWARN && !string.IsNullOrEmpty(pRt.pTelNo)) {
                                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pTelNo });
                                            }
                                            else {
                                                foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _telRecord.wTel });
                                                }
                                            }
                                        }
                                        else {
                                            List<GetUsrSMSTel_AgentAuthUpResult> _UsrSMSTelAuthList = new List<GetUsrSMSTel_AgentAuthUpResult>();
                                            _UsrSMSTelAuthList = _dc.GetUsrSMSTel_AgentAuthUp(_agent.wAgentCodeIn, 0, __SMSUserType.Agent, "", _smsType).ToList();
                                            foreach (GetUsrSMSTel_AgentAuthUpResult _telRecord in _UsrSMSTelAuthList) {
                                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _telRecord.wTel });
                                            }
                                        }
                                        //發送給AGNET 及 CUSTOMER
                                        SetBeforeProcessSMS(_agent, _zhTW_Msg, _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Agent, pRt.pPreviewMode, ref pMsg);
                                    }
                                    else {
                                        //只發送給 CUSTOMER
                                        SetBeforeProcessSMS(_agent, _zhTW_Msg, _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Customer, pRt.pPreviewMode, ref pMsg);
                                    }
                                    _telStr = "";
                                    foreach (eSMSTelDtl _tel in _SMSTelDtl) {
                                        if (!string.IsNullOrEmpty(_telStr))
                                            _telStr += ", \r\n";
                                        _telStr += _tel.wTelNo;
                                    }
                                    //_rtnSMSList Popup SMS 顯示已發送的SMS
                                    _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                    _SMSResultModel.wAgentCName = _agent.wCName;
                                    _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                    _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                    _SMSResultModel.wAgentEName = _agent.wEName;
                                    _SMSResultModel.wTelNo = string.IsNullOrEmpty(pRt.pTelNo) ? _telStr : pRt.pTelNo;
                                    _SMSResultModel.wMessage = _rtnStrList[0];
                                    _rtnSMSList.Add(_SMSResultModel);

                                }
                            }
                            //發送管理層, 只有中文, 不分語言 _rtnStrList[0] 已是中文

                            #region 管理層 SMS

                            foreach (string _manageSMSType in ManageSMSTypeList) {

                                #region 管理層 Template
                                if (_smsTemplateType == SMSTemplateType.SMS_VIP_BIRTHDAY_CLIENT || _smsTemplateType == SMSTemplateType.SMS_CRM_DEPTRESPROOM_CL3 || _smsTemplateType == SMSTemplateType.SMS_CRM_DEPTRESPROOM_CSAHC) break;

                                GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                _se.SetRules(_l1List, _l2List, _l3List);
                                _ReturnSMSEbola = new SMSEbola() {
                                    Lang = "zh-TW",//pRt.bLang,
                                    TemplateType = _smsEbolaTemplateType,
                                    RecipientType = RecipientType.MANAGEMENT
                                };
                                _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);

                                _ReturnSMSEbola = _se.SMSEngineProcess(
                                _ReturnSMSEbola
                                , null);
                                _rtnStrList = new List<string>();
                                _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);

                                #endregion 管理層 Template

                                //SEARCH SMS 有管理層
                                List<GetUsrSMSGroupBySMSTypeResult> _GetUsrSMSGroupBySMSTypeLst = new List<GetUsrSMSGroupBySMSTypeResult>();
                                _GetUsrSMSGroupBySMSTypeLst = _dc.GetUsrSMSGroupBySMSType(__SMSUserType.Management, 0, _manageSMSType).ToList();
                                //如有管理層
                                if (_GetUsrSMSGroupBySMSTypeLst.Count > 0) {
                                    //管理層電話, 如果有2個管理層, 會所有管理層及電話以一個header 生成
                                    _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                                    _ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp ?? "", _manageSMSType, _agent.wAgentCodeIn, pRt.pCompNo).ToList();

                                    if (_ManageSMSTelList?.Count() > 0 && _manageSMSType == SMSTemplateType.SMS_VIP_BIRTHDAY) {
                                        if (_smsTemplateType == SMSTemplateType.SMS_VIP_BIRTHDAY_BOSS) {
                                            _ManageSMSTelList = _ManageSMSTelList.Where(obj => obj.wSMSGrp == "SMS_GRP_VIP_BIRTHDAY_BOSS").ToList();
                                        }
                                        else if (_smsTemplateType == SMSTemplateType.SMS_VIP_BIRTHDAY_MANAGE) {
                                            _ManageSMSTelList = _ManageSMSTelList.Where(obj => obj.wSMSGrp == "SMS_GRP_VIP_BIRTHDAY_MANAGE").ToList();
                                        }
                                    }

                                    _telStr = "";
                                    _SMSTelDtl = new List<eSMSTelDtl>();
                                    foreach (GetUsrSMSTel_ForManageResult _telRecord in _ManageSMSTelList) {
                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                            wLang = __Lang.HKG,
                                            wTelNo = _telRecord.wTel,
                                            wSMSGrp = _telRecord.wSMSGrp,
                                            wIsIntApp = _telRecord.wIsIntApp,
                                            wIsSunPeople = _telRecord.wIsSunPeople,
                                            wIsSunPeopleID = _telRecord.wIsSunPeopleID,
                                            wIsUOApp = _telRecord.wIsUOApp,
                                            wIsUOSMS = _telRecord.wIsUOSMS
                                        });
                                        if (!string.IsNullOrEmpty(_telStr))
                                            _telStr += ", \r\n";
                                        _telStr += _telRecord.wTel;
                                    }
                                    _smsMessage = new List<SMSMessage>();
                                    _smsMessage.Add(new SMSMessage { wLang = "HKG", wMessage = _rtnStrList[0] });
                                    SetBeforeProcessSMS(new GetAgent_ByKeyResult(), _zhTW_Msg, _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                    //_rtnSMSList Popup SMS 顯示已發送的SMS
                                    if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_OPEN || pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_EXIT) {
                                        _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                        _SMSResultModel.wAgentCName = _agent.wCName;
                                        _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                        _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                        _SMSResultModel.wAgentEName = _agent.wEName;
                                        _SMSResultModel.wTelNo = string.IsNullOrEmpty(pRt.pTelNo) ? _telStr : pRt.pTelNo;
                                        _SMSResultModel.wMessage = _rtnStrList[0];
                                        _rtnSMSList.Add(_SMSResultModel);
                                    }
                                }
                            }

                            #endregion 管理層 SMS

                            //只SEND給電投客人
                            #region 電投客人
                            if (pRt.pSMSType == SMSTemplateType.SMS_SCMV3_TELB_NEWCUSTOMER || pRt.pSMSType == SMSTemplateType.SMS_SCMV3_TELB_RESETPW) {
                                GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.CUSTOMER, _custlang, ref _l1List, ref _l2List, ref _l3List);
                                _se.SetRules(_l1List, _l2List, _l3List);

                                _SMSEbola = new SMSEbola() {
                                    Lang = _custlang,
                                    TemplateType = _smsEbolaTemplateType,
                                    RecipientType = RecipientType.CUSTOMER,
                                };
                                _SMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                _SMSEbola.Data.Add(_globalKey, _globalModel);
                                _SMSEbola = _se.SMSEngineProcess(
                                _SMSEbola
                                , null);
                                _smsMessage = new List<SMSMessage>();
                                _rtnStrList = new List<string>();
                                _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);

                                if (_telbCust.wTelbWrittenLang == "CHN") {
                                    _CHN_Msg = ChineseConverter.Convert(_rtnStrList[0], ChineseConversionDirection.TraditionalToSimplified);
                                    _smsMessage.Add(new SMSMessage { wLang = _custWrittenLang, wMessage = _CHN_Msg });
                                }
                                else {
                                    _smsMessage.Add(new SMSMessage { wLang = _custWrittenLang, wMessage = _rtnStrList[0] });
                                }

                                _SMSTelDtl = new List<eSMSTelDtl>();
                                _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                                long _telbCustomerID = 0;

                                _UsrSMSTelList = _dc.GetUsrSMSTel("", _telbCust.RowID, __SMSUserType.Customer, "", _smsType).ToList();
                                foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _telbCust.wTelbWrittenLang, wTelNo = _telRecord.wTel });
                                }
                                //_SMSTelDtl.Add(new eSMSTelDtl { wLang = _custWrittenLang, wTelNo = _telbCust.wTelbSMS });

                                if (_custlang != "zh-TW") {
                                    GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.CUSTOMER, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                    _se.SetRules(_l1List, _l2List, _l3List);

                                    _SMSEbola = new SMSEbola() {
                                        Lang = "zh-TW",
                                        TemplateType = _smsEbolaTemplateType,
                                        RecipientType = RecipientType.CUSTOMER,
                                    };
                                    _SMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                    _SMSEbola.Data.Add(_globalKey, _globalModel);
                                    _SMSEbola = _se.SMSEngineProcess(
                                    _SMSEbola
                                    , null);
                                    _rtnStrList = new List<string>();
                                    _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);
                                }
                                SetBeforeProcessSMS(new GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Customer, pRt.pPreviewMode, ref pMsg);
                                _telStr = "";
                                foreach (eSMSTelDtl _tel in _SMSTelDtl) {
                                    if (!string.IsNullOrEmpty(_telStr))
                                        _telStr += ", \r\n";
                                    _telStr += _tel.wTelNo;
                                }
                                _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                _SMSResultModel.wAgentCName = _agent.wCName;
                                _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                _SMSResultModel.wAgentEName = _agent.wEName;
                                _SMSResultModel.wTelNo = string.IsNullOrEmpty(pRt.pTelNo) ? _telStr : pRt.pTelNo;
                                _SMSResultModel.wMessage = _rtnStrList[0];
                                _rtnSMSList.Add(_SMSResultModel);
                            }
                            #endregion

                            #region MD Follow SMS OP#11497
                            if (_smsTypeToFollowStaff.Contains(pRt.pSMSType.ToString()) || _smsTypeToFollowTeam.Contains(pRt.pSMSType.ToString()) || pRt.pSMSType.ToString() == SMSTemplateType.SMS_AGENT_FOLLOW_UPD) {

                                //SMSTemplateType.SMS_ACCOUNTTYPE比較特別，因為內容跟wWrittenLang有關係，所以這裡特殊處理
                                if (pRt.pSMSType == SMSTemplateType.SMS_ACCOUNTTYPE) {
                                    _AccountTypeUpDownV2Model.wWrittenLang = "zh-TW";
                                }
                                #region 管理層 Template
                                GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                _se.SetRules(_l1List, _l2List, _l3List);

                                _ReturnSMSEbola = new SMSEbola() {
                                    Lang = "zh-TW",//pRt.bLang,
                                    TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                    RecipientType = RecipientType.MANAGEMENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                };
                                _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);
                                _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                _ReturnSMSEbola = _se.SMSEngineProcess(
                                   _ReturnSMSEbola
                                   , null);
                                _rtnStrList = new List<string>();
                                _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                #endregion 管理層 Template
                                _telStr = "";
                                _SMSTelDtl = new List<eSMSTelDtl>();
                                AgentFollowLst = new List<GetSMSAgentFollowResult>();
                                TeamFollowLst = new List<string>();
                                if (_SMSAgentFollow.Count > 0) {
                                    AgentFollowLst = _SMSAgentFollow; // _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID).ToList();
                                    TeamFollowLst = _SMSAgentFollow.Select(s => s.wTeamSunPeopleID).Distinct().ToList();
                                }
                                else {
                                    //OP#11497
                                    if (_MDStaffFollowSMSLst_MainInCharge.Contains(pRt.pSMSType.ToString()))
                                        _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _agent.wAgentCodeIn, "DEVELOP", "Y").ToList();
                                    else if (_MDStaffFollowSMSLst.Contains(pRt.pSMSType.ToString()))
                                        _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _agent.wAgentCodeIn, "DEVELOP", "N").ToList();
                                    else
                                        _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _agent.wAgentCodeIn, "", "N").ToList();

                                    AgentFollowLst = _SMSAgentFollow;
                                    TeamFollowLst = _SMSAgentFollow.Select(s => s.wTeamSunPeopleID).Distinct().ToList();
                                }

                                if (_smsTypeToFollowStaff.Contains(pRt.pSMSType.ToString())) {

                                    foreach (GetSMSAgentFollowResult _followRecord in AgentFollowLst) {
                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                            wLang = __Lang.HKG,
                                            wTelNo = _followRecord.wADAccount,
                                            wSMSGrp = "",
                                            wIsIntApp = 'N',
                                            wIsSunPeople = 'N',
                                            wIsUOApp = 'N',
                                            wIsUOSMS = 'N',
                                            wIsSunPeopleID = 'A'
                                        });
                                        if (!string.IsNullOrEmpty(_telStr))
                                            _telStr += ", \r\n";
                                        _telStr += _followRecord.wADAccount;
                                    }
                                }
                                if (_smsTypeToFollowTeam.Contains(pRt.pSMSType.ToString())) {

                                    foreach (string _teamID in TeamFollowLst) {
                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                            wLang = __Lang.HKG,
                                            wTelNo = _teamID,
                                            wSMSGrp = "",
                                            wIsIntApp = 'N',
                                            wIsSunPeople = 'A',
                                            wIsUOApp = 'N',
                                            wIsUOSMS = 'N',
                                            wIsSunPeopleID = 'N'
                                        });
                                        if (!string.IsNullOrEmpty(_telStr))
                                            _telStr += ", \r\n";
                                        _telStr += _teamID;
                                    }
                                }
                                if (_smsType == SMSTemplateType.SMS_AGENT_FOLLOW_UPD) {

                                    foreach (var _ad in pRt.pSMSAgentFollowUpdModel.wADAccounts) {
                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                            wLang = __Lang.HKG,
                                            wTelNo = _ad.Value.ToString(),
                                            wSMSGrp = "",
                                            wIsIntApp = 'N',
                                            wIsSunPeople = 'N',
                                            wIsUOApp = 'N',
                                            wIsUOSMS = 'N',
                                            wIsSunPeopleID = 'A'
                                        });
                                        if (!string.IsNullOrEmpty(_telStr))
                                            _telStr += ", \r\n";
                                        _telStr += _ad.Value.ToString();
                                    }
                                }
                                _smsMessage = new List<SMSMessage>();
                                _smsMessage.Add(new SMSMessage { wLang = "HKG", wMessage = _rtnStrList[0] });
                                SetBeforeProcessSMS(new GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);

                            }
                            #endregion MD Follow SMS OP#11497

                            #endregion 只發送Agent & Customer, 不發送上線

                            #endregion set sms ebola
                        }
                        else {
                            int _smsLevel = 1;
                            //_upLevelKey = "upiou";
                            Share.Models.SMS.SMSForeignShareTelModel _telRec = new SMSForeignShareTelModel();
                            List<iouOutStanding> _upBodyList = new List<iouOutStanding>();

                            //如沒有上線使用中文語言
                            if (_SMSLineIOUOutstanding.Where(q => q.wWrittenLang == __Lang.HKG).Count() == 0) {
                                _upBodyList.Add(new iouOutStanding() { wLang = __Lang.HKG, wUpBody = "" });
                            }
                            //loop 所有上線語言
                            foreach (GetSMSLineIOUOutstandingResult _IOU in _SMSLineIOUOutstanding) {
                                _upBodyList.Add(new iouOutStanding() { wLang = _IOU.wWrittenLang, wUpBody = "" });
                            }
                            //loop 上線以生成SMS
                            string _finalBPlayAgentPortionStr = string.Empty;
                            string exclude_sms_OrgBody = _dc.GetSysTable_ByItemCode_SMS("EXCLUDE_SMS_IOU_DETAIL_LINE").Select(s => s.wValue).FirstOrDefault();
                            foreach (GetSMSLineIOUOutstandingResult _IOU in _SMSLineIOUOutstanding) {
                                try {
                                    _SMSTelDtl = new List<eSMSTelDtl>();
                                    _smsMessage = new List<SMSMessage>();
                                    _lang = LanguageUtils.CountryCodeToLangCode(_IOU.wWrittenLang);
                                    Share.Models.SMS.SMSLineIOUModel _trm = _IOU.CastWithPropertyNames<Share.Models.SMS.SMSLineIOUModel>();

                                    _trm.wIsIOUV2 = "N";
                                    //if (_IS_SMS_IOU_V2 == "Y") {
                                    //    bool isGetAgentSummaryCredit_UpLvl_V2 = true;
                                    //    if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL) {
                                    //        isGetAgentSummaryCredit_UpLvl_V2 = false;
                                    //        if (_dataTableRollIOU != null)
                                    //            if (_dataTableRollIOU.wIsIOUV2 == "Y")
                                    //                isGetAgentSummaryCredit_UpLvl_V2 = true;
                                    //    }
                                    //    if (isGetAgentSummaryCredit_UpLvl_V2) {
                                    //        GetAgentSummaryCredit_UpLvl_V2Result _V2Result = _dc.GetAgentSummaryCredit_UpLvl_V2(_IOU.wAgentCodeIn, 'N').FirstOrDefault();
                                    //        _trm = SetSMSLineIOUOutstandingV2(_trm, _V2Result);
                                    //    }
                                    //}
                                    ////_lang = "zh-TW";

                                    _trm.wIOUList = _SMSIOUList.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                                    _SMSIOUResult.wWrittenLang = _IOU.wWrittenLang;

                                    GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.AGENT, _lang, ref _l1List, ref _l2List, ref _l3List);
                                    _se.SetRules(_l1List, _l2List, _l3List);

                                    _SMSEbola = new SMSEbola() {
                                        Lang = _lang,//pRt.bLang,
                                        TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                        RecipientType = RecipientType.AGENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                    };

                                    _SMSIOUResult.wBPlayAgentPortionStr = string.Empty;

                                    //OP#19874
                                    if (_IOU.wAgentCodeIn != _SMSIOUResult.wAgentCodeIn && (pRt.pSMSType == SMSTemplateType.SMS_IOU || pRt.pSMSType == SMSTemplateType.SMS_IOURTN)) {
                                        //一定係下至上兩層, _SMSIOUResult 下線, _IOU 上線
                                        if (!String.IsNullOrEmpty(_IOU.wBPlayAgentPortionStr)) {
                                            //hanled spqGetSMSBPlayShareTelLst returns unstable, 股東時有時無 下線&自己 的佔成
                                            if (!_IOU.wBPlayAgentPortionStr.Contains(_finalBPlayAgentPortionStr) || String.IsNullOrEmpty(_finalBPlayAgentPortionStr)) {
                                                _finalBPlayAgentPortionStr += _IOU.wBPlayAgentPortionStr;
                                            }
                                            _SMSIOUResult.wBPlayAgentPortionStr = _finalBPlayAgentPortionStr + (String.IsNullOrEmpty(_finalBPlayAgentPortionStr) ? "" : Environment.NewLine);
                                        }
                                    }


                                    if (pRt.pSMSType == SMSTemplateType.SMS_WELCOME_UPAGENT_NOTICE) {
                                        (_smsDataObj as SMSAgentWelcomeUpNoticeModel).wUpAgentCode_Display = _IOU.wAgentCode_Display;
                                        (_smsDataObj as SMSAgentWelcomeUpNoticeModel).wUpAgentCName = _IOU.wAgentCName;
                                        (_smsDataObj as SMSAgentWelcomeUpNoticeModel).wUpAgentEName = _IOU.wAgentEName;
                                    }

                                    _SMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);

                                    _trm.wCageName = pRt.bLineGrpCompCName;
                                    _trm.wAgentList = _SMSLineIOUOutstanding.Select(s => new Share.Models.SMS.AgentModel() {
                                        wAgentCode = s.wAgentCode,
                                        wCName = s.wAgentCName,
                                        wGroupNo = s.wGroupNo,
                                        wAgentNo = s.wAgentNo,
                                        wUseCode = s.wAgentCode + (s.wAgentLevel == 2 ? "" : (" " + s.wAgentCName))
                                    }).ToList();

                                    _trm.wIOUList = _SMSIOUList.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();

                                    _trm.wCageName = pRt.pCageCName;
                                    _trm.wIsDirectlyInvolved = _isDirectlyInvolved;
                                    _trm.wSMSLevel = _smsLevel;
                                    _trm.wExculeAgent = pRt.pExcludeAgent ?? "";

                                    _trm.wUpBody = "";

                                    foreach (iouOutStanding _iouUp in _upBodyList) {
                                        _trm.wWrittenLang = _iouUp.wLang;
                                        if (!exclude_sms_OrgBody.Contains(_trm.wLineGrp) || (_trm.wAgentLevel != 1 && _trm.wAgentLevel != 2))
                                            _iouUp.wUpBody += _trm.wUpBodyOrg;
                                    }

                                    _trm.wWrittenLang = _IOU.wWrittenLang;
                                    _trm.wUpBody = _upBodyList.Where(q => q.wLang == _IOU.wWrittenLang).FirstOrDefault().wUpBody;

                                    _SMSEbola.Data.Add(_upLevelKey, _trm);
                                    _SMSEbola.Data.Add(_globalKey, _globalModel);
                                    //if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                                    //    _SMSEbola.Data.Add("iou", _dataTableRollIOU);
                                    //wCageName
                                    _SMSEbola = _se.SMSEngineProcess(
                                        _SMSEbola
                                        , null);

                                    _rtnStrList = new List<string>();
                                    _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);

                                    //加入訊息到 _smsMessage
                                    if (_IOU.wWrittenLang == "CHN") {
                                        _CHN_Msg = ChineseConverter.Convert(_SMSEbola.DebugStageList.Last().Content, ChineseConversionDirection.TraditionalToSimplified);
                                        _smsMessage.Add(new SMSMessage { wLang = _IOU.wWrittenLang, wMessage = _CHN_Msg });
                                    }
                                    else {
                                        _smsMessage.Add(new SMSMessage { wLang = _IOU.wWrittenLang, wMessage = _SMSEbola.DebugStageList.Last().Content });
                                    }

                                    //loop上線之戶口
                                    _agent = _dc.GetAgent_ByKey(_IOU.wAgentCodeIn).FirstOrDefault();

                                    //如果戶口人語言不是中文, 沒有中文語言MSG, 要GEN 中文 系統顯示用
                                    #region
                                    if (_lang != "zh-TW") {
                                        _lang = "zh-TW";

                                        GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                        _se.SetRules(_l1List, _l2List, _l3List);

                                        _ReturnSMSEbola = new SMSEbola() {
                                            Lang = _lang,//pRt.bLang,
                                            TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                            RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                        };
                                        _trm.wWrittenLang = __Lang.HKG;
                                        _SMSIOUResult.wWrittenLang = __Lang.HKG;

                                        if (pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH || pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH_RTN) {
                                            (_smsDataObj as SMSRollingCashModel).wWrittenLang = __Lang.HKG;
                                        }
                                        if (pRt.pSMSType == SMSTemplateType.SMS_CREDIT) {
                                            (_smsDataObj as SMSCreditModel).wWrittenLang = __Lang.HKG;
                                        }
                                        if (pRt.pSMSType == SMSTemplateType.SMS_CREDIT_PRESET) {
                                            (_smsDataObj as SMSCreditPresetModel).wWrittenLang = __Lang.HKG;
                                        }
                                        if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL) {
                                            (_smsDataObj as SMSRollingModel).wWrittenLang = __Lang.HKG;
                                        }
                                        //if (pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPEN || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONT ||
                                        //  pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSECONT ||
                                        //  pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_SETTLE_CU) {
                                        //    _ReturnSMSEbola.Data.Add("telRec", _telRec);
                                        //    _ForeignCustStatus.wWrittenLang = __Lang.HKG;
                                        //}
                                        if (pRt.pSMSType == SMSTemplateType.SMS_IOURTN || pRt.pSMSType == SMSTemplateType.SMS_IOU ||
                                            pRt.pSMSType == SMSTemplateType.SMS_IOURTN_FOREIGN || pRt.pSMSType == SMSTemplateType.SMS_IOU_FOREIGN ||
                                            pRt.pSMSType == SMSTemplateType.SMS_IOURTN_OPERATE || pRt.pSMSType == SMSTemplateType.SMS_IOU_OPERATE) {
                                            _trm.wUpBody = _upBodyList.Where(q => q.wLang == __Lang.HKG).FirstOrDefault().wUpBody;
                                        }
                                        _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);

                                        _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);
                                        _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                        //if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                                        //    _ReturnSMSEbola.Data.Add("iou", _dataTableRollIOU);
                                        _ReturnSMSEbola = _se.SMSEngineProcess(
                                           _ReturnSMSEbola
                                           , null);
                                        _rtnStrList = new List<string>();
                                        _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                    }
                                    #endregion

                                    _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                                    _UsrSMSTelList = _dc.GetUsrSMSTel(_agent.wAgentCodeIn, 0, __SMSUserType.Agent, "", _smsType).ToList();
                                    _telStr = "";
                                    foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                        _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _telRecord.wTel });
                                        if (!string.IsNullOrEmpty(_telStr))
                                            _telStr += ", \r\n";
                                        _telStr += _telRecord.wTel;
                                    }

                                    // 更改戶口電話時加發信息給舊電話
                                    if (_smsType == SMSTemplateType.SMS_AGENTUPD && pRt.pAgentCodeIn == _agent.wAgentCodeIn) {
                                        foreach (var _orgTel in pRt.pOrgSMSTel) {
                                            if (!_UsrSMSTelList.Where(m => m.wSMSGrp == "SMS_GRP_ACCOUNT" && m.wTel == _orgTel).Any()) {
                                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _orgTel });
                                                if (!string.IsNullOrEmpty(_telStr))
                                                    _telStr += ", \r\n";
                                                _telStr += _orgTel;
                                            }
                                        }
                                    }

                                    #region check send sms
                                    bool smsSend = true;
                                    //如果不是股東組, 公司(share group) 就需要收到SMS
                                    if (_IOU.wRollSMSUnderAgent == 'N') {
                                        if (_IOU.wIsShareGrp == 'Y' /*|| _IOU.wAgentLevel == 1*/) {
                                            smsSend = false;
                                        }
                                        ////如果ROLLING CASH 沒有欠MARKER, 又沒有佔成B單, 不發送, 除level3
                                        //if (pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH) {
                                        //    if ((_smsDataObj as SMSRollingCashModel).wOutStandingAmt == 0 &&
                                        //        _IOU.wAgentCodeIn != pRt.pAgentCodeIn &&
                                        //        !_SMSLineBPlayList.Where(s => s.wRatio > 0).Select(s => s.wAgentCodeIn).Contains(_IOU.wAgentCodeIn) &&
                                        //        (_IOU.wAgentLevel != 3 || (_SMSLineBPlayList.Count() == 0 && _IOU.wAgentLevel == 3))) {
                                        //        smsSend = false;
                                        //    }
                                        //}
                                        //if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL) {
                                        //    if ((_smsDataObj as SMSRollingModel).wOutStandingAmt == 0 && (_smsDataObj as SMSRollingModel).wCapitalCIOU == 0 &&
                                        //        (_smsDataObj as SMSRollingModel).wCapitalIOU == 0 && (_smsDataObj as SMSRollingModel).wCapitalShare == 0 &&
                                        //        (_smsDataObj as SMSRollingModel).wCapitalMIOU == 0 &&
                                        //        _IOU.wAgentCodeIn != pRt.pAgentCodeIn &&
                                        //        !_SMSLineBPlayList.Where(s => s.wRatio > 0).Select(s => s.wAgentCodeIn).Contains(_IOU.wAgentCodeIn) &&
                                        //        (_IOU.wAgentLevel != 3 || (_SMSLineBPlayList.Count() == 0 && _IOU.wAgentLevel == 3))) {
                                        //        smsSend = false;
                                        //    }
                                        //}
                                    }
                                    #endregion check send sms

                                    if (smsSend) {
                                        SetBeforeProcessSMS(_agent, _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Agent, pRt.pPreviewMode, ref pMsg);
                                        _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                        _SMSResultModel.wAgentCName = _agent.wCName;
                                        _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                        _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                        _SMSResultModel.wAgentEName = _agent.wEName;
                                        _SMSResultModel.wTelNo = _telStr;
                                        _SMSResultModel.wMessage = _rtnStrList[0];
                                        _rtnSMSList.Add(_SMSResultModel);

                                    }
                                    //管理層, 只收取LEVEL 3 的上線SMS 
                                    if (_agent.wAgentLevel == 3) {
                                        #region 管理層 Template
                                        GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                        _se.SetRules(_l1List, _l2List, _l3List);

                                        _ReturnSMSEbola = new SMSEbola() {
                                            Lang = "zh-TW",//pRt.bLang,
                                            TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                            RecipientType = RecipientType.MANAGEMENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                        };
                                        //if (pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPEN || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONT ||
                                        //  pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSECONT ||
                                        //  pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_SETTLE_CU) {
                                        //    _ReturnSMSEbola.Data.Add("telRec", _telRec);
                                        //}
                                        _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                        _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);
                                        _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                        //if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                                        //    _ReturnSMSEbola.Data.Add("iou", _dataTableRollIOU);
                                        _ReturnSMSEbola = _se.SMSEngineProcess(
                                           _ReturnSMSEbola
                                           , null);
                                        _rtnStrList = new List<string>();
                                        _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                        #endregion 管理層 Template
                                        foreach (string _manageSMSType in ManageSMSTypeList) {
                                            //SEARCH SMS 有管理層
                                            List<GetUsrSMSGroupBySMSTypeResult> _GetUsrSMSGroupBySMSTypeLst = new List<GetUsrSMSGroupBySMSTypeResult>();
                                            _GetUsrSMSGroupBySMSTypeLst = _dc.GetUsrSMSGroupBySMSType(__SMSUserType.Management, 0, _manageSMSType).ToList();
                                            //如有管理層
                                            if (_GetUsrSMSGroupBySMSTypeLst.Count > 0) {
                                                //管理層電話, 如果有2個管理層, 會所以管理層及電話以一個header 生成
                                                _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                                                _ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, _manageSMSType, _agent.wAgentCodeIn, pRt.pCompNo).ToList();
                                                _telStr = "";
                                                _SMSTelDtl = new List<eSMSTelDtl>();
                                                foreach (GetUsrSMSTel_ForManageResult _telRecord in _ManageSMSTelList) {
                                                    _SMSTelDtl.Add(new eSMSTelDtl {
                                                        wLang = __Lang.HKG,
                                                        wTelNo = _telRecord.wTel,
                                                        wSMSGrp = _telRecord.wSMSGrp,
                                                        wIsIntApp = _telRecord.wIsIntApp,
                                                        wIsSunPeople = _telRecord.wIsSunPeople,
                                                        wIsUOApp = _telRecord.wIsUOApp,
                                                        wIsUOSMS = _telRecord.wIsUOSMS
                                                    });
                                                    if (!string.IsNullOrEmpty(_telStr))
                                                        _telStr += ", \r\n";
                                                    _telStr += _telRecord.wTel;
                                                }
                                                _smsMessage = new List<SMSMessage>();
                                                _smsMessage.Add(new SMSMessage { wLang = "HKG", wMessage = _rtnStrList[0] });
                                                SetBeforeProcessSMS(new GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                            }
                                        }
                                    }

                                    //#region MD Follow SMS OP#11497
                                    if (_smsTypeToFollowStaff.Contains(pRt.pSMSType.ToString()) || _smsTypeToFollowTeam.Contains(pRt.pSMSType.ToString())) {
                                        if ((_FollowLevel3Lst.Contains(pRt.pSMSType.ToString()) && _agent.wAgentLevel == 3) ||
                                            (_FollowNoUpLevelLst.Contains(pRt.pSMSType.ToString()) && _IOU.wAgentCodeIn == pRt.pAgentCodeIn) ||
                                            (!_FollowLevel3Lst.Contains(pRt.pSMSType.ToString()) && !_FollowNoUpLevelLst.Contains(pRt.pSMSType.ToString()))
                                            ) {
                                            #region 管理層 Template
                                            GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                            _se.SetRules(_l1List, _l2List, _l3List);

                                            _ReturnSMSEbola = new SMSEbola() {
                                                Lang = "zh-TW",//pRt.bLang,
                                                TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                                RecipientType = RecipientType.MANAGEMENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                            };
                                            if (pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPEN || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONT ||
                                              pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSECONT ||
                                              pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_SETTLE_CU) {
                                                _ReturnSMSEbola.Data.Add("telRec", _telRec);
                                            }
                                            _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                            _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);
                                            _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                            //if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                                            //    _ReturnSMSEbola.Data.Add("iou", _dataTableRollIOU);
                                            _ReturnSMSEbola = _se.SMSEngineProcess(
                                               _ReturnSMSEbola
                                               , null);
                                            _rtnStrList = new List<string>();
                                            _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                            #endregion 管理層 Template
                                            _telStr = "";
                                            _SMSTelDtl = new List<eSMSTelDtl>();
                                            AgentFollowLst = new List<GetSMSAgentFollowResult>();
                                            TeamFollowLst = new List<string>();
                                            //OP#11497
                                            if (_MDStaffFollowSMSLst.Contains(pRt.pSMSType.ToString()))
                                                _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _IOU.wAgentCodeIn, "DEVELOP", "Y").ToList();
                                            else
                                                _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _IOU.wAgentCodeIn, "", "N").ToList();

                                            AgentFollowLst = _SMSAgentFollow;
                                            TeamFollowLst = _SMSAgentFollow.Select(s => s.wTeamSunPeopleID).Distinct().ToList();

                                            if (_smsTypeToFollowStaff.Contains(pRt.pSMSType.ToString())) {

                                                foreach (GetSMSAgentFollowResult _followRecord in AgentFollowLst) {
                                                    _SMSTelDtl.Add(new eSMSTelDtl {
                                                        wLang = __Lang.HKG,
                                                        wTelNo = _followRecord.wADAccount,
                                                        wSMSGrp = "",
                                                        wIsIntApp = 'N',
                                                        wIsSunPeople = 'N',
                                                        wIsUOApp = 'N',
                                                        wIsUOSMS = 'N',
                                                        wIsSunPeopleID = 'A'
                                                    });
                                                    if (!string.IsNullOrEmpty(_telStr))
                                                        _telStr += ", \r\n";
                                                    _telStr += _followRecord.wADAccount;
                                                }
                                            }
                                            if (_smsTypeToFollowTeam.Contains(pRt.pSMSType.ToString())) {

                                                foreach (string _teamID in TeamFollowLst) {
                                                    _SMSTelDtl.Add(new eSMSTelDtl {
                                                        wLang = __Lang.HKG,
                                                        wTelNo = _teamID,
                                                        wSMSGrp = "",
                                                        wIsIntApp = 'N',
                                                        wIsSunPeople = 'A',
                                                        wIsUOApp = 'N',
                                                        wIsUOSMS = 'N',
                                                        wIsSunPeopleID = 'N'
                                                    });
                                                    if (!string.IsNullOrEmpty(_telStr))
                                                        _telStr += ", \r\n";
                                                    _telStr += _teamID;
                                                }
                                            }
                                            _smsMessage = new List<SMSMessage>();
                                            _smsMessage.Add(new SMSMessage { wLang = "HKG", wMessage = _rtnStrList[0] });
                                            SetBeforeProcessSMS(new GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);

                                        }
                                    }
                                    //#endregion MD Follow SMS OP#11497
                                    _isDirectlyInvolved = false;

                                    pMsg = "";

                                }
                                catch (Exception _ex) {
                                    //AcsUtils.WriteEvtLog("", _ex);
                                    AcsUtils.WriteEvtLog("QueueInfo", new Exception(pRt.pRowID + " " + pRt.pSMSType.ToString() + " " + _ex.Message));
                                }
                                finally {
                                    _smsLevel++;
                                }
                            }
                        }
                    }
                    return _rtnSMSList;
                }
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                Data.AcsUtils.WriteEvtLog("QueueInfo", new Exception(pRt.pRowID + " " + pRt.pSMSType.ToString() + " " + _ex.Message));
                throw new Exception(_ex.Message);
            }
        }
        public void SetBeforeProcessSMS(DataContext.GetAgent_ByKeyResult agentResult, string smsMsg, List<SMSMessage> lstMsg, SetTransferSMSRt pRt, List<eSMSTelDtl> smsTelDtl, string smsType, string pSendType, bool pPreviewMode, ref string pMsg) {
            string _telStr = "";

            #region Special for AA1

            bool requestNotSend = false;
            //Special for AA1 不收RollingCash & TableRoll SMS, Status 會轉做新加入R = Request Not Send
            if ((pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH || pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                && pRt.pAgentCodeIn != agentResult.wAgentCodeIn && agentResult.wAgentCodeIn == "1000010180") {
                requestNotSend = true;
            }

            #endregion Special for AA1

            if (!pPreviewMode) {
                foreach (eSMSTelDtl _telRecord in smsTelDtl.OrderBy(q => q.wTelNo)) {
                    if (!string.IsNullOrEmpty(_telStr))
                        _telStr += ",";
                    _telStr += _telRecord.wTelNo;
                }
                List<Share.Models.SMS.eSMSExten> _sms = new List<Share.Models.SMS.eSMSExten>();
                List<Share.Models.SMS.eSMSMessage> _smsMsg = new List<Share.Models.SMS.eSMSMessage>();
                Share.Models.SMS.eSMSExten _data = new Share.Models.SMS.eSMSExten() {
                    RowID = 0,
                    wCompNo = pRt.pCompNo,
                    wCageCodeIn = pRt.pCageCodeIn,
                    wLineGrp = agentResult.wLineGrp ?? pRt.pLineGrp, //Share.Global.LoginInfo.wLineGrp
                    wDate = DateTime.UtcNow.AddHours(8),
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wMessage = smsMsg,
                    wSendGrp = (string.IsNullOrEmpty(agentResult.wAgentCodeIn) ? _telStr : agentResult.wAgentCodeIn) + ";",
                    wAgentLevel = agentResult.wAgentLevel == 0 ? 99 : agentResult.wAgentLevel,
                    wRelatedAgentCodeIn = "",
                    wSendDateTime = DateTime.UtcNow.AddHours(8),
                    wShift = string.Empty,
                    wType = smsType,
                    wStatus = (pRt.pNotSendMode ? "C" : (requestNotSend ? "R" : "Q")),
                    wRoomId = null,
                    wIsSentUpLvl = 'N',
                    wBatchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                    //wReferRid = agentResult.RowID,
                    wReferRid = pRt.pRowID,
                    wActionDt = pRt.pActionDt,
                    wUpdBy = pRt.pUpdBy,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wSendType = pSendType
                };
                _sms.Add(_data);
                foreach (SMSMessage data in lstMsg) {
                    Share.Models.SMS.eSMSMessage _msgData = new Share.Models.SMS.eSMSMessage() {
                        wLang = data.wLang,
                        wRefRowID = 0,
                        wMessage = data.wMessage
                    };
                    _smsMsg.Add(_msgData);
                }

                Share.Models.SMS.SetProcessSMSModel _setRt = new Share.Models.SMS.SetProcessSMSModel() {
                    pDataSMS = _sms,
                    pDataSMSMsg = _smsMsg,
                    pDataSMSTelDtl = smsTelDtl,
                    pMainCompNo = pRt.bMainCompNo,
                    pActionType = pRt.bActionType,
                    pNonceToken = pRt.bNonceToken
                };
                int? pErrCode = null;
                SetProcessSMS(_setRt, ref pErrCode, ref pMsg);
                if (pErrCode == 0) {
                    pMsg = "OK";
                }
            }
        }

        public string SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement _XMLSMS = null;
                    XElement _XMLSMSMSg = null;
                    XElement _XMLSMSExtandDtl = null;
                    GetSMSAgentAssistanceRt _bdRt = new GetSMSAgentAssistanceRt();
                    string[] _smsTypeToBD = { SMSTemplateType.SMS_CUSTWINLOSS_EXIT.ToString(), SMSTemplateType.SMS_CUSTWINLOSS_OPEN.ToString() };

                    // Send BD Copy
                    try {
                        foreach (var _item in pRt.pDataSMS) {
                            if (_smsTypeToBD.Contains(_item.wType)) {
                                _bdRt.pSmsType = _item.wType;
                                _bdRt.pReferRid = _item.wReferRid ?? 0;
                                string _bdTel = string.Empty;
                                GetSMSAgentAssistanceResult _bdResult = GetSMSAgentAssistance(_bdRt);

                                if (_bdResult != null) {
                                    _bdTel = _bdResult.wPriResponseTel ?? "";
                                    if (!string.IsNullOrEmpty(_bdResult.wPriResponseTel) && !string.IsNullOrEmpty(_bdResult.wSecResponseTel)) {
                                        _bdTel += ",";
                                    }
                                    _bdTel += _bdResult.wSecResponseTel ?? "";
                                }

                                _item.wCRMTel = _bdTel;
                            }
                        }
                    }
                    catch (Exception _ex) {
                        Data.AcsUtils.WriteEvtLog("CRM", _ex);
                    }

                    string _pXMLSMS = Transform.ToXML<Share.Models.SMS.eSMSExten>(pRt.pDataSMS).InnerXml;
                    string _pXMLSMSMsg = Transform.ToXML<Share.Models.SMS.eSMSMessage>(pRt.pDataSMSMsg).InnerXml;
                    string _pXMLSMSExtandDtl = Transform.ToXML<Share.Models.SMS.eSMSTelDtl>(pRt.pDataSMSTelDtl ?? new List<eSMSTelDtl>()).InnerXml;
                    _XMLSMS = XElement.Parse(_pXMLSMS);
                    _XMLSMSMSg = XElement.Parse(_pXMLSMSMsg);
                    _XMLSMSExtandDtl = XElement.Parse(_pXMLSMSExtandDtl);
                    _dc.SetProcessSMS(_XMLSMS, _XMLSMSMSg, _XMLSMSExtandDtl, pRt.pActionType, pRt.pMainCompNo, pRt.pNonceToken, ref pErrCode, ref pMsg);
                    if (Data.AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                Data.AcsUtils.WriteEvtLog("SetProcessSMS", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        private GetSMSAgentAssistanceResult GetSMSAgentAssistance(GetSMSAgentAssistanceRt pRt) {
            GetSMSAgentAssistanceResult _result = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _result = _dc.GetSMSAgentAssistance(pRt.pSmsType, pRt.pReferRid).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                Data.AcsUtils.WriteEvtLog("CheckGetTelFromCRM", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public void SetDailyExpRollingSMS(DateTime pDate, string pSettleYearMth, string pAgentCodeIn) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    int _timeout = _dc.CommandTimeout;
                    //int? ErrCode = 0;
                    string pMsg = string.Empty;
                    long? _systemUserRID = Convert.ToInt64(_dc.GetSysTable_ByItemCode("SYSTEM_USER_RID").Select(q => q.wValue).FirstOrDefault() ?? "0");

                    Model.DailyExpModel _DailyExp = new Model.DailyExpModel();

                    // Gen 月結 Try Run -- Skip Gen MonthEnd, schedule Gen完MonthEnd已再行
                    //_dc.CommandTimeout = 10 * 60; // Set Time out
                    //_dc.SetMthEndInfo(10, pSettleYearMth, pAgentCodeIn, "", "H", "Y", "Y", "1", "ALL", 1, 0, null, _systemUserRID, ref ErrCode, ref pMsg);

                    //_dc.CommandTimeout = _timeout; // Reset Time out
                    //if (ErrCode == 0) {

                    _dc.CommandTimeout = 5 * 60; // Set Time out
                    List<GetDailyExpRollingSMSDtlResult> _dailyExpDtl = _dc.GetDailyExpRollingSMSDtl(pAgentCodeIn, "mac01", pDate).ToList();
                    List<GetDailyExpSMSPointBalResult> _dailyPointBal = _dc.GetDailyExpSMSPointBal(pAgentCodeIn, "mac01", pDate).ToList();
                    _dc.CommandTimeout = _timeout; // Reset Time out

                    WriteEvtLog("DailyExpRollingSMS", string.Format("Total agent count: {0}", _dailyExpDtl.Count()));

                    foreach (GetDailyExpRollingSMSDtlResult _rtn in _dailyExpDtl) {
                        _DailyExp = _rtn.CastWithPropertyNames<Model.DailyExpModel>();
                        List<GetDailyExpSMSPointBalResult> _balLst = _dailyPointBal.Where(s => s.wAgentCodeIn == _rtn.wAgentCodeIn).ToList();
                        string _balStr = GetDailyExpSMSPointBalStr(_balLst);
                        _DailyExp.wTotalSettlePointStr = _balStr;

                        GetAgent_ByKeyResult _agent = _dc.GetAgent_ByKey(_DailyExp.wAgentCodeIn).FirstOrDefault();
                        //_DailyExp.wWrittenLang = "zh-TW";
                        _DailyExp.wWrittenLang = _agent.wWrittenLang;

                        pMsg = "";
                        SetTransferSMSRt pRt = new SetTransferSMSRt();
                        pRt.pAgentCodeIn = _rtn.wAgentCodeIn;
                        pRt.pDate = pDate;
                        pRt.pSMSType = SMSTemplateType.SMS_EXPDAILY_COMPLEX;
                        pRt.bMainCompNo = 10;
                        pRt.pCompNo = 10;
                        pRt.pCageCodeIn = "1000000001";
                        pRt.pUpdBy = 1000000000;
                        pRt.pData = _DailyExp;

                        // Not Send, Update to send later
                        //pRt.pPreviewMode = false;
                        //pRt.pNotSendMode = true;

                        try {
                            SetTransferSMS(pRt, ref pMsg);
                        }
                        catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex); ;
                            throw new Exception(_ex.Message);
                        }
                    }

                    //}
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Data.AcsUtils.WriteEvtLog("DailyExpRollingSMS_Error", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetDailyExpPointSMSV3(DateTime pDate, string pSettleYearMth, string pAgentCodeIn) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    int _timeout = _dc.CommandTimeout;
                    string pMsg = string.Empty;

                    Model.DailyExpModelV3 _DailyExp = new Model.DailyExpModelV3();
                    _dc.CommandTimeout = 5 * 60; // Set Time out
                    List<GetDailyExpPointSMSDtlResult> _dailyExpDtl = _dc.GetDailyExpPointSMSDtl(pAgentCodeIn, "mac01", pDate).ToList();
                    _dc.CommandTimeout = _timeout; // Reset Time out

                    WriteEvtLog("SetDailyExpPointSMSV3", string.Format("Total agent count: {0}", _dailyExpDtl.Count()));

                    foreach (GetDailyExpPointSMSDtlResult _rtn in _dailyExpDtl) {
                        _DailyExp = _rtn.CastWithPropertyNames<Model.DailyExpModelV3>();

                        GetAgent_ByKeyResult _agent = _dc.GetAgent_ByKey(_DailyExp.wAgentCodeIn).FirstOrDefault();
                        _DailyExp.wWrittenLang = _agent.wWrittenLang;

                        pMsg = "";
                        SetTransferSMSRt pRt = new SetTransferSMSRt();
                        pRt.pAgentCodeIn = _rtn.wAgentCodeIn;
                        pRt.pDate = pDate;
                        pRt.pSMSType = SMSTemplateType.SMS_EXPDAILY_V3;
                        pRt.bMainCompNo = 10;
                        pRt.pCompNo = 10;
                        pRt.pCageCodeIn = "1000000001";
                        pRt.pUpdBy = 1000000000;
                        pRt.pData = _DailyExp;

                        try {
                            SetTransferSMS(pRt, ref pMsg);
                        }
                        catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex); ;
                            throw new Exception(_ex.Message);
                        }
                    }
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Data.AcsUtils.WriteEvtLog("SetDailyExpPointSMSV3", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetTelbAgentDailySumSMS(string pAgentCodeIn, DateTime pDate) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string pMsg = string.Empty;

                    GetAgent_ByKeyResult _agent = _dc.GetAgent_ByKey(pAgentCodeIn).FirstOrDefault();
                    if (_agent != null) {
                        // Send SMS	
                        SetTransferSMSRt pRt = new SetTransferSMSRt();
                        pRt.pAgentCodeIn = pAgentCodeIn;
                        pRt.pDate = pDate;
                        pRt.pSMSType = SMSTemplateType.SMS_TELB_AGENT_DAILY_SUM;
                        pRt.bMainCompNo = 10;
                        pRt.pCompNo = 10;
                        pRt.pCageCodeIn = "1000000001";
                        pRt.pUpdBy = 1000000000;

                        try {
                            SetTransferSMS(pRt, ref pMsg);
                        }
                        catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex); ;
                            throw new Exception(_ex.Message);
                        }
                    }
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// 2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包  買點
        /// </summary>
        /// <param name="pRowID"></param>
        public void SetTelebetWalletAgentAssignPointSMS(long pRowID) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string pMsg = string.Empty;

                    // Send SMS	
                    SetTransferSMSRt pRt = new SetTransferSMSRt();
                    pRt.pRowID = pRowID;
                    pRt.pSMSType = SMSTemplateType.SMS_TELB_WALLET_AGENT_ASSIGN_POINT;
                    pRt.bMainCompNo = 10;
                    pRt.pCompNo = 10;
                    pRt.pCageCodeIn = "1000000001";
                    pRt.pUpdBy = 1000000000;

                    try {
                        SetTransferSMS(pRt, ref pMsg);
                    }
                    catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex); ;
                        throw new Exception(_ex.Message);
                    }
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// 2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包  客人退點
        /// </summary>
        /// <param name="pRowID"></param>
        public void SetTelebetWalletCustFundOutSMS(long pRowID) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string pMsg = string.Empty;

                    // Send SMS	
                    SetTransferSMSRt pRt = new SetTransferSMSRt();
                    pRt.pRowID = pRowID;
                    pRt.pSMSType = SMSTemplateType.SMS_TELB_WALLET_CUST_FUND_OUT;
                    pRt.bMainCompNo = 10;
                    pRt.pCompNo = 10;
                    pRt.pCageCodeIn = "1000000001";
                    pRt.pUpdBy = 1000000000;

                    try {
                        SetTransferSMS(pRt, ref pMsg);
                    }
                    catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex); ;
                        throw new Exception(_ex.Message);
                    }
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string GetDailyExpSMSPointBalStr(List<GetDailyExpSMSPointBalResult> pRemainLst) {
            string _rtn = string.Empty;
            string _ExpirePeriod = string.Empty;
            decimal _TotalSum = 0;
            List<GetDailyExpSMSPointBalResult> _tmpList = new List<GetDailyExpSMSPointBalResult>();

            if (pRemainLst.Count > 0) {
                // 港幣(共通)
                _tmpList = pRemainLst.Where(s => s.wLocationGrp == "" && s.wCurrCode == "HKD" && s.wDrinkGrp == '0').ToList();

                if (_tmpList.Count > 0) {
                    _TotalSum = _tmpList.Sum(s => s.wAmount);
                    _rtn += "\r\n<wtxtHKD>(<wtxtShare>): " + _TotalSum.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";

                    foreach (GetDailyExpSMSPointBalResult _BalData in _tmpList) {
                        _ExpirePeriod = Func.GetDayFormatByPeriod(_BalData.wExpirePeriod);
                        _ExpirePeriod = _ExpirePeriod == "" ? " (<wtxtUnlimited>)" : "<wtxtTo>" + _ExpirePeriod;

                        _rtn += "\r\n<wtxtPointExpireDate>: " + _BalData.wAmount.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>" + _ExpirePeriod;
                    }
                }

                // 港幣(不共通)
                _TotalSum = 0;
                _TotalSum = pRemainLst.Where(s => s.wLocationGrp == "" && s.wCurrCode == "HKD" && s.wDrinkGrp == '1').Sum(s => s.wAmount);

                if (_TotalSum > 0) {
                    _rtn += (_rtn == string.Empty ? "" : "\r\n") + "\r\n<wtxtHKD>(<wtxtNonShare>): " + _TotalSum.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint> (<wtxtUnlimited>)";
                }

                // 人民幣(共通)
                _tmpList = pRemainLst.Where(s => s.wLocationGrp == "" && s.wCurrCode == "CNY" && s.wDrinkGrp == '0').ToList();

                if (_tmpList.Count > 0) {
                    _TotalSum = _tmpList.Sum(s => s.wAmount);
                    _rtn += (_rtn == string.Empty ? "" : "\r\n") + "\r\n<wtxtCNY>(<wtxtShare>): " + _TotalSum.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";

                    foreach (GetDailyExpSMSPointBalResult _BalData in _tmpList) {
                        _ExpirePeriod = Func.GetDayFormatByPeriod(_BalData.wExpirePeriod);
                        _ExpirePeriod = _ExpirePeriod == "" ? " (<wtxtUnlimited>)" : "<wtxtTo>" + _ExpirePeriod;

                        _rtn += "\r\n<wtxtPointExpireDate>: " + _BalData.wAmount.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>" + _ExpirePeriod;
                    }
                }

                // 人民幣(不共通)
                _TotalSum = 0;
                _TotalSum = pRemainLst.Where(s => s.wLocationGrp == "" && s.wCurrCode == "CNY" && s.wDrinkGrp == '1').Sum(s => s.wAmount);

                if (_TotalSum > 0) {
                    _rtn += (_rtn == string.Empty ? "" : "\r\n") + "\r\n<wtxtCNY>(<wtxtNonShare>): " + _TotalSum.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint> (<wtxtUnlimited>)";
                }

                // 披索
                _tmpList = pRemainLst.Where(s => s.wLocationGrp == "" && s.wCurrCode == "PHP").ToList();

                if (_tmpList.Count > 0) {
                    _TotalSum = _tmpList.Sum(s => s.wAmount);
                    _rtn += (_rtn == string.Empty ? "" : "\r\n") + "\r\n<wtxtPHP>: " + _TotalSum.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";

                    foreach (GetDailyExpSMSPointBalResult _BalData in _tmpList) {
                        _ExpirePeriod = Func.GetDayFormatByPeriod(_BalData.wExpirePeriod);
                        _ExpirePeriod = _ExpirePeriod == "" ? " (<wtxtUnlimited>)" : "<wtxtTo>" + _ExpirePeriod;

                        _rtn += "\r\n<wtxtPointExpireDate>: " + _BalData.wAmount.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>" + _ExpirePeriod;
                    }
                }

                // 澳洲積分
                _tmpList = pRemainLst.Where(s => s.wLocationGrp == "" && s.wCurrCode == "AUD").ToList();

                if (_tmpList.Count > 0) {
                    _TotalSum = _tmpList.Sum(s => s.wAmount);
                    //_rtn += (_rtn == string.Empty ? "" : "\r\n") + "\r\n<wtxtAusPointBal>:";
                    _rtn += (_rtn == string.Empty ? "" : "\r\n") + "\r\n<wtxtAUD>: " + _TotalSum.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";

                    foreach (GetDailyExpSMSPointBalResult _BalData in _tmpList) {
                        _ExpirePeriod = Func.GetDayFormatByPeriod(_BalData.wExpirePeriod);
                        _ExpirePeriod = _ExpirePeriod == "" ? " (<wtxtUnlimited>)" : "<wtxtTo>" + _ExpirePeriod;

                        //_rtn += "\r\n<wtxt" + _BalData.wCurrCode + "><wtxtPointExpireDate>: " + _BalData.wAmount.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>" + _ExpirePeriod;
                        _rtn += "\r\n<wtxtPointExpireDate>: " + _BalData.wAmount.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>" + _ExpirePeriod;
                    }

                    _rtn += "\r\n<wtxtNote>";
                }

                _rtn = "\r\n<wtxtTotalSettlePoint>:" + _rtn;
            }

            return _rtn;
        }

        public List<GetSMSAirTicketBookingResult> GetSMSAirTicketBooking(long pBookingRid, string pGuid, string pLangCd) {
            try {
                List<GetSMSAirTicketBookingResult> _result = new List<GetSMSAirTicketBookingResult>();
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _result = _dc.GetSMSAirTicketBooking(pBookingRid, pGuid, pLangCd).ToList();
                }
                return _result;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetSMSAirTicketBooking_ReminderResult> GetSMSAirTicketBooking_Reminder(string pAgentCodeIn, string pPassengerRidXML, string pGuid, string pLangCd) {
            try {
                List<GetSMSAirTicketBooking_ReminderResult> _result = new List<GetSMSAirTicketBooking_ReminderResult>();
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    XElement _PassengerRidXML;
                    _PassengerRidXML = XElement.Parse(pPassengerRidXML);
                    _result = _dc.GetSMSAirTicketBooking_Reminder(pAgentCodeIn, _PassengerRidXML, pGuid, pLangCd).ToList();
                }
                return _result;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSRoomBooking_ReminderResult> GetSMSRoomBooking_Reminder(string pAgentCodeIn, string pBookingRoomRidXML, string pGuid, string pLangCd) {
            try {
                List<GetSMSRoomBooking_ReminderResult> _result = new List<GetSMSRoomBooking_ReminderResult>();
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    XElement _BookingRoomRidXML;
                    _BookingRoomRidXML = XElement.Parse(pBookingRoomRidXML);
                    _result = _dc.GetSMSRoomBooking_Reminder(pAgentCodeIn, _BookingRoomRidXML, pGuid, pLangCd).ToList();
                }
                return _result;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSRoomBookingAgency_ReminderResult> GetSMSRoomBookingAgency_Reminder(string pAgentCodeIn, string pBookingRoomRidXML, string pGuid, string pLangCd) {
            try {
                List<GetSMSRoomBookingAgency_ReminderResult> _result = new List<GetSMSRoomBookingAgency_ReminderResult>();
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    XElement _BookingRoomRidXML;
                    _BookingRoomRidXML = XElement.Parse(pBookingRoomRidXML);
                    _result = _dc.GetSMSRoomBookingAgency_Reminder(pAgentCodeIn, _BookingRoomRidXML, pGuid, pLangCd).ToList();
                }
                return _result;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSAirTicketBookingWait_ReminderResult> GetSMSAirTicketBookingWait_Reminder(string pAgentCodeIn, string pPassengerRidXML, string pGuid, string pLangCd) {
            try {
                List<GetSMSAirTicketBookingWait_ReminderResult> _result = new List<GetSMSAirTicketBookingWait_ReminderResult>();
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    XElement _PassengerRidXML;
                    _PassengerRidXML = XElement.Parse(pPassengerRidXML);
                    _result = _dc.GetSMSAirTicketBookingWait_Reminder(pAgentCodeIn, _PassengerRidXML, pGuid, pLangCd).ToList();
                }
                return _result;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetSMSCheckInBookingResult> GetSMSCheckInBooking(long pBookingRid, string pGuid, string pLangCd) {
            try {
                List<GetSMSCheckInBookingResult> _result = new List<GetSMSCheckInBookingResult>();
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _result = _dc.GetSMSCheckInBooking(pBookingRid, pGuid, pLangCd).ToList();
                }
                return _result;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCRMDBLookupResult> GetCRMLookup(string pLangCd) {
            List<GetCRMDBLookupResult> _result = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _result = _dc.GetCRMDBLookup(pLangCd).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public GetAgent_ByKeyResult GetAgent_ByKey(string pAgentCodeIn) {
            GetAgent_ByKeyResult _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetAgent_ByKey(pAgentCodeIn).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetSMSHeliBookingResult GetSMSHeliBooking(long pBookingRid, string pGuid, string pLangCd) {
            GetSMSHeliBookingResult _rtn = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtn = _dc.GetSMSHeliBooking(pBookingRid, pGuid, pLangCd).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetSMSShowBookingResult GetSMSShowBooking(long pBookingRid, string pGuid, string pLangCd) {
            GetSMSShowBookingResult _rtn = null;
            List<GetSMSShowBookingResult> _rtnList = new List<GetSMSShowBookingResult>();
            int _totalTicketQty = 0;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtnList = _dc.GetSMSShowBooking(pBookingRid, pGuid, pLangCd).ToList();
                    foreach (GetSMSShowBookingResult _rc in _rtnList) {
                        _totalTicketQty += _rc.wShowTicketQuantity ?? 0;
                    }
                    _rtn = _rtnList.FirstOrDefault();

                    _rtn.wShowTicketQuantity = _totalTicketQty;
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSMSPrivatePlaneBookingResult> GetSMSPrivatePlaneBooking(long pBookingRid, string pGuid, string pLangCd) {
            List<GetSMSPrivatePlaneBookingResult> _rtn = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtn = _dc.GetSMSPrivatePlaneBooking(pBookingRid, pGuid, pLangCd).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSMSPrivatePlaneBooking_ReminderResult> GetSMSPrivatePlaneBooking_Reminder(string pAgentCodeIn, string pBookingRidXML, string pGuid, string pLangCd) {
            List<GetSMSPrivatePlaneBooking_ReminderResult> _rtn = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    XElement _BookingRidXML;
                    _BookingRidXML = XElement.Parse(pBookingRidXML);
                    _rtn = _dc.GetSMSPrivatePlaneBooking_Reminder(pAgentCodeIn, _BookingRidXML, pGuid, pLangCd).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetSMSFerryBookingResult GetSMSFerryBooking(long pBookingRid, string pGuid, string pLangCd) {
            GetSMSFerryBookingResult _rtn = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtn = _dc.GetSMSFerryBooking(pBookingRid, pGuid, pLangCd).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetSMSLeadingBookingResult GetSMSLeadingBooking(long pBookingRid, string pGuid, string pLangCd) {
            GetSMSLeadingBookingResult _rtn = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtn = _dc.GetSMSLeadingBooking(pBookingRid, pGuid, pLangCd).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetSMSPickupDropOffBookingResult GetSMSPickupDropOffBooking(long pBookingRid, string pGuid, string pLangCd) {
            GetSMSPickupDropOffBookingResult _rtn = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtn = _dc.GetSMSPickupDropOffBooking(pBookingRid, pGuid, pLangCd).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<GetSMSCustwinlossOpenResult> GetSMSCustwinlossOpen(string pAgentCodeIn, string pCompNo, string pLangCd) {
            try {
                List<GetSMSCustwinlossOpenResult> _result = new List<GetSMSCustwinlossOpenResult>();
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _result = _dc.GetSMSCustwinlossOpen(pAgentCodeIn, pCompNo, pLangCd).ToList();
                }
                return _result;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetMDTripSMS() {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string pMsg = string.Empty;
                    List<GetUsrSMSTel_ForManageResult> _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                    List<GetTripSMSMsgFromTraceResult> _rtnLst = _dc.GetTripSMSMsgFromTrace(0).ToList();
                    string _telStr = "";
                    if (_rtnLst != null && _rtnLst.Count > 0) {
                        // Send SMS	

                        //公司和櫃檯暫時用10，需要改過來2017-09-08
                        SetTransferSMSRt pRt = new SetTransferSMSRt();
                        pRt.pAgentCodeIn = string.Empty;
                        pRt.pSMSType = SMSTemplateType.SMS_MD_TRIP;
                        pRt.bMainCompNo = 10;
                        pRt.pCompNo = 10;
                        pRt.pCageCodeIn = "1000000001";
                        pRt.pUpdBy = 1000000000;

                        GetAgent_ByKeyResult _agentResult = new GetAgent_ByKeyResult() {
                            wAgentCodeIn = string.Empty,
                            wLineGrp = string.Empty,
                            wAgentLevel = 0
                        };

                        List<SMSMessage> _smsMessage = null;

                        List<eSMSTelDtl> _SMSTelDtl = null;

                        try {
                            foreach (GetTripSMSMsgFromTraceResult _result in _rtnLst) {
                                _agentResult.wAgentCodeIn = _result.wAgentCodeIn;
                                _smsMessage = new List<SMSMessage>();
                                _smsMessage.Add(new SMSMessage() { wLang = "HKG", wMessage = _result.wSMSMsg });

                                pRt.pAgentCodeIn = _result.wAgentCodeIn;
                                pRt.pRowID = _result.wTripRid ?? 0;

                                _SMSTelDtl = new List<eSMSTelDtl>();
                                //_SMSTelDtl.Add(new eSMSTelDtl { wLang = __Lang.HKG, wTelNo = "" });

                                //string[] _telLst = _result.wTelSMS.Split(',');
                                //foreach (string _Tel in _telLst) {
                                //    _SMSTelDtl.Add(new eSMSTelDtl { wLang = "HKG", wTelNo = _Tel, wIsSunPeople = 'A' });
                                //}
                                //SEARCH SMS 有管理層
                                List<GetUsrSMSGroupBySMSTypeResult> _GetUsrSMSGroupBySMSTypeLst = new List<GetUsrSMSGroupBySMSTypeResult>();
                                _GetUsrSMSGroupBySMSTypeLst = _dc.GetUsrSMSGroupBySMSType(__SMSUserType.Management, 0, SMSTemplateType.SMS_MD_TRIP).ToList();
                                //如有管理層
                                if (_GetUsrSMSGroupBySMSTypeLst.Count > 0) {
                                    //管理層電話, 如果有2個管理層, 會所有管理層及電話以一個header 生成
                                    _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                                    _ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp ?? "", SMSTemplateType.SMS_MD_TRIP, _result.wAgentCodeIn, 10).ToList();

                                    _telStr = "";
                                    _SMSTelDtl = new List<eSMSTelDtl>();
                                    foreach (GetUsrSMSTel_ForManageResult _telRecord in _ManageSMSTelList) {
                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                            wLang = __Lang.HKG,
                                            wTelNo = _telRecord.wTel,
                                            wSMSGrp = _telRecord.wSMSGrp,
                                            wIsIntApp = _telRecord.wIsIntApp,
                                            wIsSunPeople = _telRecord.wIsSunPeople,
                                            wIsSunPeopleID = _telRecord.wIsSunPeopleID,
                                            wIsUOApp = _telRecord.wIsUOApp,
                                            wIsUOSMS = _telRecord.wIsUOSMS
                                        });
                                        if (!string.IsNullOrEmpty(_telStr))
                                            _telStr += ", \r\n";
                                        _telStr += _telRecord.wTel;
                                    }
                                    //2017-12-25 放到下面一起call了
                                    //SetBeforeProcessSMS(_agentResult, _result.wSMSMsg, _smsMessage, pRt, _SMSTelDtl, SMSTemplateType.SMS_MD_TRIP, __SMSUserType.Agent, false, ref pMsg);
                                }

                                //版面：OP#15350 2017-12-25
                                //MD客戶的行程訊息在發送時要轉一份給戶口目前的跟進人 (sunpoeple sms)(要包含所有跟進人, 不分department)
                                //這個可以看一下[spa].[SetSMSDtl], @pSMSProvider = 'SUNPPL_ID' 這個位置, NAME = mUsr - ADACCOUNT
                                List<GetMDAgentFollow_TripSMSResult> _GetMDAgentFollow_TripSMSLst = _dc.GetMDAgentFollow_TripSMS(_result.wAgentCodeIn).ToList();
                                if (_GetMDAgentFollow_TripSMSLst.Count > 0) {
                                    foreach (GetMDAgentFollow_TripSMSResult _telRecord in _GetMDAgentFollow_TripSMSLst) {
                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                            wLang = __Lang.HKG,
                                            wTelNo = _telRecord.wADAccount,
                                            wSMSGrp = string.Empty,
                                            wIsSunPeopleID = 'A'
                                        });
                                    }
                                }

                                if (_GetUsrSMSGroupBySMSTypeLst.Count > 0 || _GetMDAgentFollow_TripSMSLst.Count > 0) {
                                    SetBeforeProcessSMS(_agentResult, _result.wSMSMsg, _smsMessage, pRt, _SMSTelDtl, SMSTemplateType.SMS_MD_TRIP, __SMSUserType.Agent, false, ref pMsg);
                                }
                            }
                        }
                        catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                            throw new Exception(_ex.Message);
                        }
                    }
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3StartTeleBettingSMS(long pCustomerRID, decimal pCapitalAmt, string pGunner) {
            try {
                string pMsg = string.Empty;
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.bActionType = 'I';
                pRt.bMainCompNo = 33;
                pRt.pRowID = pCustomerRID;
                pRt.pCompNo = 33;
                pRt.pCageCodeIn = "3300000001";
                pRt.pLineGrp = "";
                pRt.pUpdBy = 1000000000;
                pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELB_STARTBET;
                pRt.wCapitalAmt = pCapitalAmt;
                pRt.wGunner = pGunner;

                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex); ;
                    throw new Exception(_ex.Message);
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3TelbNewCustomerSMS(long pCustomerRID) {
            try {
                string pMsg = string.Empty;
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.bActionType = 'I';
                pRt.bMainCompNo = 33;
                pRt.pRowID = pCustomerRID;
                pRt.pCompNo = 33;
                pRt.pCageCodeIn = "3300000001";
                pRt.pLineGrp = "";
                pRt.pUpdBy = 1000000000;
                pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELB_NEWCUSTOMER;

                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex); ;
                    throw new Exception(_ex.Message);
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3TelbResendPasswordSMS(long pCustomerRID) {
            try {
                string pMsg = string.Empty;
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.bActionType = 'I';
                pRt.bMainCompNo = 33;
                pRt.pRowID = pCustomerRID;
                pRt.pCompNo = 33;
                pRt.pCageCodeIn = "3300000001";
                pRt.pLineGrp = "";
                pRt.pUpdBy = 1000000000;
                pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELB_RESENDPW;

                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex); ;
                    throw new Exception(_ex.Message);
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3TelbResetPasswordSMS(long pCustomerRID) {
            try {
                string pMsg = string.Empty;
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.bActionType = 'I';
                pRt.bMainCompNo = 33;
                pRt.pRowID = pCustomerRID;
                pRt.pCompNo = 33;
                pRt.pCageCodeIn = "3300000001";
                pRt.pLineGrp = "";
                pRt.pUpdBy = 1000000000;
                pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELB_RESETPW;

                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex); ;
                    throw new Exception(_ex.Message);
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3TelbAgentWebPasswordSMS(string pAgentCodeIn) {
            try {
                string pMsg = string.Empty;
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.bActionType = 'I';
                pRt.bMainCompNo = 33;
                pRt.pAgentCodeIn = pAgentCodeIn;
                pRt.pCompNo = 33;
                pRt.pCageCodeIn = "3300000001";
                pRt.pLineGrp = "";
                pRt.pUpdBy = 1000000000;
                pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELB_AGENT_WEBPW;

                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex); ;
                    throw new Exception(_ex.Message);
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3TelbAgentResetWebPasswordSMS(string pAgentCodeIn) {
            try {
                string pMsg = string.Empty;
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.bActionType = 'I';
                pRt.bMainCompNo = 33;
                pRt.pAgentCodeIn = pAgentCodeIn;
                pRt.pCompNo = 33;
                pRt.pCageCodeIn = "3300000001";
                pRt.pLineGrp = "";
                pRt.pUpdBy = 1000000000;
                pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELB_AGENT_RESET_WEBPW;

                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex); ;
                    throw new Exception(_ex.Message);
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3TelbExitSMS(long pAdmissionID) {
            try {
                string pMsg = string.Empty;
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.bActionType = 'I';
                pRt.bMainCompNo = 33;
                pRt.pRowID = pAdmissionID;
                pRt.pCompNo = 33;
                pRt.pCageCodeIn = "3300000001";
                pRt.pLineGrp = "";
                pRt.pUpdBy = 1000000000;
                pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELB_EXIT;

                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex); ;
                    throw new Exception(_ex.Message);
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3TelebetWalletAgentAssignPointSMS(long pRowID) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string pMsg = string.Empty;

                    // Send SMS	
                    SetTransferSMSRt pRt = new SetTransferSMSRt();
                    pRt.pRowID = pRowID;
                    pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT;
                    pRt.bMainCompNo = 10;
                    pRt.pCompNo = 10;
                    pRt.pCageCodeIn = "1000000001";
                    pRt.pUpdBy = 1000000000;

                    try {
                        SetTransferSMS(pRt, ref pMsg);
                    }
                    catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex); ;
                        throw new Exception(_ex.Message);
                    }
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3TelebetWalletCustFundOutSMS(long pRowID) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string pMsg = string.Empty;

                    // Send SMS	
                    SetTransferSMSRt pRt = new SetTransferSMSRt();
                    pRt.pRowID = pRowID;
                    pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELB_WALLET_CUST_FUND_OUT;
                    pRt.bMainCompNo = 10;
                    pRt.pCompNo = 10;
                    pRt.pCageCodeIn = "1000000001";
                    pRt.pUpdBy = 1000000000;

                    try {
                        SetTransferSMS(pRt, ref pMsg);
                    }
                    catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex); ;
                        throw new Exception(_ex.Message);
                    }
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3TelebetFundInFromEasyBetSMS(long pRowID) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string pMsg = string.Empty;

                    // Send SMS	
                    SetTransferSMSRt pRt = new SetTransferSMSRt();
                    pRt.pRowID = pRowID;
                    pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELB_FUND_IN_FROM_EASYBET;
                    pRt.bMainCompNo = 10;
                    pRt.pCompNo = 10;
                    pRt.pCageCodeIn = "1000000001";
                    pRt.pUpdBy = 1000000000;

                    try {
                        SetTransferSMS(pRt, ref pMsg);
                    }
                    catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex); ;
                        throw new Exception(_ex.Message);
                    }
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3TelbAgentDailySumSMS(string pAgentCodeIn, DateTime pDate) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string pMsg = string.Empty;

                    // Send SMS	
                    SetTransferSMSRt pRt = new SetTransferSMSRt();
                    pRt.pAgentCodeIn = pAgentCodeIn;
                    pRt.pDate = pDate;
                    pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELB_AGENT_DAILY_SUM;
                    pRt.bMainCompNo = 10;
                    pRt.pCompNo = 10;
                    pRt.pCageCodeIn = "1000000001";
                    pRt.pUpdBy = 1000000000;

                    try {
                        SetTransferSMS(pRt, ref pMsg);
                    }
                    catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        throw new Exception(_ex.Message);
                    }
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3EasyBetAgentDailySMS(string pAgentCodeIn, DateTime pDate) {
            try {
                string pMsg = string.Empty;

                // Send SMS	
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.pAgentCodeIn = pAgentCodeIn;
                pRt.pDate = pDate;
                pRt.pSMSType = SMSTemplateType.SMS_SCMV3_EASYBET_AGENT_DAILY;
                pRt.bMainCompNo = 10;
                pRt.pCompNo = 10;
                pRt.pCageCodeIn = "1000000001";
                pRt.pUpdBy = 1000000000;

                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex);
                    throw new Exception(_ex.Message);
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3EasyBetSunPeopleDailySMS(DateTime pDate) {
            try {
                string pMsg = string.Empty;

                // Send SMS	
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.pDate = pDate;
                pRt.pSMSType = SMSTemplateType.SMS_SCMV3_EASYBET_SUNPEOPLE_DAILY;
                pRt.bMainCompNo = 95;
                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex);
                    throw new Exception(_ex.Message);
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3SunPeopleEasyBetAssignPointSMS(long pRowID) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string pMsg = string.Empty;

                    // Send SMS	
                    SetTransferSMSRt pRt = new SetTransferSMSRt();
                    pRt.pRowID = pRowID;
                    pRt.pSMSType = SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT;
                    pRt.bMainCompNo = 10;
                    pRt.pCompNo = 10;
                    pRt.pCageCodeIn = "1000000001";
                    pRt.pUpdBy = 1000000000;

                    try {
                        SetTransferSMS(pRt, ref pMsg);
                    }
                    catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex); ;
                        throw new Exception(_ex.Message);
                    }
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3SunPeopleEasyBetFundOutSMS(long pRowID) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string pMsg = string.Empty;

                    // Send SMS	
                    SetTransferSMSRt pRt = new SetTransferSMSRt();
                    pRt.pRowID = pRowID;
                    pRt.pSMSType = SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT;
                    pRt.bMainCompNo = 10;
                    pRt.pCompNo = 10;
                    pRt.pCageCodeIn = "1000000001";
                    pRt.pUpdBy = 1000000000;

                    try {
                        SetTransferSMS(pRt, ref pMsg);
                    }
                    catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex); ;
                        throw new Exception(_ex.Message);
                    }
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSCMv3TelebetChangeZoneSMS(long pRowID, string pStatus, string pTableName) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string pMsg = string.Empty;

                    // Send SMS	
                    SetTransferSMSRt pRt = new SetTransferSMSRt();
                    pRt.pRowID = pRowID;
                    pRt.pStatus = pStatus;
                    pRt.pTableName = pTableName;
                    pRt.pSMSType = SMSTemplateType.SMS_SCMV3_TELEBET_CHANGE_ZONE;
                    pRt.bMainCompNo = 10;
                    pRt.pCompNo = 10;
                    pRt.pCageCodeIn = "1000000001";
                    pRt.pUpdBy = 1000000000;

                    try {
                        SetTransferSMS(pRt, ref pMsg);
                    }
                    catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex); ;
                        throw new Exception(_ex.Message);
                    }
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }


        public void SetSCMv3MoreThanEightMillionDailySMS(DateTime pDate, string pTranType) {
            try {
                string pMsg = string.Empty;

                // Send SMS	
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.pDate = pDate;
                pRt.pTranType = pTranType;
                pRt.pSMSType = SMSTemplateType.SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY;
                pRt.bMainCompNo = 95;
                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex);
                    throw new Exception(_ex.Message);
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetAgentProfileCreditSetSMS(long pRowID, string pCreditStatus) {
            try {
                string pMsg = string.Empty;

                // Send SMS	
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.pRowID = pRowID;
                pRt.pStatus = pCreditStatus;
                pRt.pSMSType = SMSTemplateType.SMS_AGENTPROFILECREDITSET;
                pRt.bMainCompNo = 95;
                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex);
                    throw new Exception(_ex.Message);
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetAgentProfileConditionSetMarkerReturnDaySMS(long pRowID, int pFromMarkerReturnDay, int pToMarkerReturnDay, string pYearMth) {
            try {
                string pMsg = string.Empty;

                // Send SMS	
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.pRowID = pRowID;
                pRt.pFromMarkerReturnDay = pFromMarkerReturnDay;
                pRt.pToMarkerReturnDay = pToMarkerReturnDay;
                pRt.pYearMth = pYearMth;
                pRt.pSMSType = SMSTemplateType.SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY;
                pRt.bMainCompNo = 95;
                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex);
                    throw new Exception(_ex.Message);
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetAgentAccountType_GSMS(long pRowID, string pIsSendVIPFollow) {
            try {
                string pMsg = string.Empty;

                // Send SMS	
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.pRowID = pRowID;
                pRt.pIsSendVIPFollow = pIsSendVIPFollow;
                pRt.pSMSType = SMSTemplateType.SMS_AGENTACCOUNTTYPE_G;
                pRt.bMainCompNo = 95;
                try {
                    SetTransferSMS(pRt, ref pMsg);
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex);
                    throw new Exception(_ex.Message);
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion sms

        public List<GetSettleTranForSalaryPDFResult> GetSettleTranForSalaryPDF(string pYearMth) {
            List<GetSettleTranForSalaryPDFResult> _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetSettleTranForSalaryPDF(pYearMth).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSalaryPDF_ByAgentCodeInResult> GetSalaryPDF_ByAgentCodeIn(string pAgentCodeIn, string pYearMth, string pType) {
            List<GetSalaryPDF_ByAgentCodeInResult> _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetSalaryPDF_ByAgentCodeIn(pAgentCodeIn, pYearMth, pType).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SetQueProcsSalaryPDFResult> SetQueProcsSalaryPDF(string pYearMth, string pAgentCodeIn) {
            List<SetQueProcsSalaryPDFResult> _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.SetQueProcsSalaryPDF(pYearMth, pAgentCodeIn).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetSMSTravelPackageBookingResult GetSMSTravelPackageBooking(long pBookingRid, string pGuid, string pLangCd) {
            GetSMSTravelPackageBookingResult _rtn = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtn = _dc.GetSMSTravelPackageBooking(pBookingRid, pGuid, pLangCd).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public GetSMSTourGuideBookingResult GetSMSTourGuideBooking(long pBookingRid, string pGuid, string pLangCd) {
            GetSMSTourGuideBookingResult _rtn = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtn = _dc.GetSMSTourGuideBooking(pBookingRid, pGuid, pLangCd).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<GetSMSAgentFollowResult> GetSMSAgentFollow(string pSmsType, long? pReferRid, string pAgentCodeIn, string pDepartment, string pIsMainInCharge) {
            List<GetSMSAgentFollowResult> _rtnList = new List<GetSMSAgentFollowResult>();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetSMSAgentFollow(pSmsType, pReferRid, pAgentCodeIn, pDepartment, pIsMainInCharge).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetDocumentByGuidResult> ProcessThumbnailPhoto(string pGuid, ref string pMsg) {
            List<GetDocumentByGuidResult> _rtnList = null;
            int? pErrCode = 0;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {

                    _rtnList = _dc.GetDocumentByGuid(pGuid, 'O').ToList();

                    foreach (GetDocumentByGuidResult data in _rtnList) {
                        string[] _fileExt = { "JPG", "JPEG", "PNG" };
                        if (_fileExt.Contains(data.wDocExt.ToUpper())) {
                            GetDocumentByGuidResult dataM = new GetDocumentByGuidResult();
                            GetDocumentByGuidResult dataS = new GetDocumentByGuidResult();
                            List<GetDocumentByGuidResult> dataMList = new List<GetDocumentByGuidResult>();
                            List<GetDocumentByGuidResult> dataSList = new List<GetDocumentByGuidResult>();

                            dataM = data;
                            dataM.wSizeType = 'M';
                            dataM.RowID = 0;
                            dataMList.Add(dataM);
                            Binary binM = dataM.wFileData;

                            dataS = data;
                            dataS.wSizeType = 'S';
                            dataS.RowID = 0;
                            dataSList.Add(dataS);
                            Binary binS = dataS.wFileData;

                            XElement pXML_M = null;
                            string _pXMLStr_M = Transform.ToXML<GetDocumentByGuidResult>(dataMList).InnerXml;
                            pXML_M = XElement.Parse(_pXMLStr_M);

                            _dc.SetDocument(pXML_M, 'I', data.wCompNo, Utils.ResampleJPG(binM.ToArray(), 750), 'N', "", ref pErrCode, ref pMsg).ToList();

                            XElement pXML_S = null;
                            string _pXMLStr_S = Transform.ToXML<GetDocumentByGuidResult>(dataSList).InnerXml;
                            pXML_S = XElement.Parse(_pXMLStr_S);

                            _dc.SetDocument(pXML_M, 'I', data.wCompNo, Utils.ResampleJPG(binM.ToArray(), 75), 'N', "", ref pErrCode, ref pMsg).ToList();

                        }
                    }
                }
                pMsg = "";
                return _rtnList;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetSMSAccountStructureResult GetSMSAccountStructure(string pAgentCodeIn) {
            GetSMSAccountStructureResult _rtn = new GetSMSAccountStructureResult();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetSMSAccountStructure(pAgentCodeIn).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public void SetOperateTableHisSMS(string pRefNo, string pIsShift) {
            try {
                GetSMSOperateTableHisResult _rtn = new GetSMSOperateTableHisResult();
                int? _rtnCode = 0;
                string _msg = string.Empty;
                using (OperateDbDataContext _dc = new OperateDbDataContext(operateconnectionString)) {
                    _rtn = _dc.GetSMSOperateTableHis(pRefNo).FirstOrDefault();
                    if (_rtn != null) {
                        List<Data.WS_OP.OpTableCodeKeyModel> _keyList = new List<Data.WS_OP.OpTableCodeKeyModel>();
                        //mAgent
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = _rtn.wAgentCodeIn });
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = _rtn.wIntroducer });

                        //mLookUp
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp", wKey = _rtn.wGameSite });

                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp", wKey = _rtn.wPlayType });

                        //mCurrency
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = _rtn.wCapitalCurrCode });
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = _rtn.wSettleCurrCode });

                        //mSysTablemCurrencyPeriod
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrencyPeriod", wKey = _rtn.wSettleCurrCode });

                        //mSysTable
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mSysTable", wKey = "OPERATE_TABLE_HIS_SMS_URL" });
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mSysTable", wKey = "OPERATE_TABLE_HIS_SMS_GROUPID" });


                        Data.WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new Data.WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();

                        Data.WS_OP.OperateSoapClient _os = new Data.WS_OP.OperateSoapClient();
                        List<Data.WS_OP.OP_GetValue_GetSMSOperateTableHisResult> _valueList = _os.OP_GetValue_GetSMSOperateTableHis(_valueRt, ref _msg).ToList();
                        if (_msg == "OK") {
                            _rtn.wAgentCName = _valueList.Where(s => s.wKey == _rtn.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault();
                            _rtn.wAgentCode_Display = _valueList.Where(s => s.wKey == _rtn.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault();
                            _rtn.wIntroAgentCName = _valueList.Where(s => s.wKey == _rtn.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault();
                            _rtn.wIntroAgentCode_Display = _valueList.Where(s => s.wKey == _rtn.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault();
                            _rtn.wGameSiteName = _valueList.Where(s => s.wKey == _rtn.wGameSite && s.wTableName == "mLookUp").Select(c => c.wValueFirst).FirstOrDefault();
                            _rtn.wPlayTypeTitle = _valueList.Where(s => s.wKey == _rtn.wPlayType && s.wTableName == "mLookUp").Select(c => c.wValueFirst).FirstOrDefault();
                            _rtn.wCapitalCurrCodeCName = _valueList.Where(s => s.wKey == _rtn.wCapitalCurrCode && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault();
                            _rtn.wSettleCurrCodeCName = _valueList.Where(s => s.wKey == _rtn.wSettleCurrCode && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault();
                            _rtn.wIsShift = pIsShift;

                            string _settleCurrCodeToHKDFxRateStr = _valueList.Where(s => s.wKey == _rtn.wSettleCurrCode && s.wTableName == "mCurrencyPeriod").Select(c => c.wValueFirst).FirstOrDefault();
                            _rtn.wSettleCurrCodeToHKDFxRate = string.IsNullOrEmpty(_settleCurrCodeToHKDFxRateStr) ? 1 : Convert.ToDecimal(_settleCurrCodeToHKDFxRateStr);

                            _rtn.wOperateTableHisSMSUrl = _valueList.Where(s => s.wKey == "OPERATE_TABLE_HIS_SMS_URL" && s.wTableName == "mSysTable").Select(c => c.wValueFirst).FirstOrDefault();
                            _rtn.wOperateTableHisSMSGroupID = _valueList.Where(s => s.wKey == "OPERATE_TABLE_HIS_SMS_GROUPID" && s.wTableName == "mSysTable").Select(c => c.wValueFirst).FirstOrDefault();

                            List<GetSMSOperateTableHisResult> _setList = new List<GetSMSOperateTableHisResult>();
                            _setList.Add(_rtn);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML<GetSMSOperateTableHisResult>(_setList).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _dc.SetProcessOperateTableHisSMS(pXML, pRefNo, ref _rtnCode, ref _msg);
                        }
                    }
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Data.AcsUtils.WriteEvtLog("SetOperateTableHisSMS_Error", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetSMSMDAgentFollowMovementDtlResult GetSMSMDAgentFollowMovementDtl(long RowID) {
            GetSMSMDAgentFollowMovementDtlResult _rtn = new GetSMSMDAgentFollowMovementDtlResult();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetSMSMDAgentFollowMovementDtl(RowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        //2018-07-03 OP#20207   OPSMAN 營運總匯SMS 6/29
        public void SetOpsTotalWinLossRollingByDateSMS(OpsTotalWinLossRollingDateParamModel pDateParam) {
            try {
                int? _rtnCode = 0;
                string _msg = string.Empty;
                using (OperateDbDataContext _dc = new OperateDbDataContext(operateconnectionString)) {
                    Data.WS_OP.OperateSoapClient _os = new Data.WS_OP.OperateSoapClient();
                    Data.WS_OP.OP_GetOpsSettlePeriod_ByDateTimeResult _settlePeriod = _os.OP_GetOpsSettlePeriod_ByDateTime(pDateParam.wThisDayEndDateTime ?? DateTime.Now, ref _msg).FirstOrDefault();
                    string _OpsManGroupID = string.Empty;
                    string _OpsUrl = string.Empty;

                    if (_msg == "OK") {
                        if (_settlePeriod == null) {
                            _settlePeriod = new Data.WS_OP.OP_GetOpsSettlePeriod_ByDateTimeResult() { wStartDateTime = DateTime.Now, wEndDateTime = DateTime.Now };
                        }

                        pDateParam.wThisMonthStartDateTime = _settlePeriod.wStartDateTime ?? DateTime.Now;
                        pDateParam.wThisMonthEndDateTime = _settlePeriod.wEndDateTime ?? DateTime.Now;

                        //取Period &  匯率
                        List<OpsTotalWinLossRollingDateParamModel> _setParamListPeriod = new List<OpsTotalWinLossRollingDateParamModel>();
                        _setParamListPeriod.Add(pDateParam);
                        XElement pXMLPeriod = null;
                        string _pXMLStrPeriod = Transform.ToXML<OpsTotalWinLossRollingDateParamModel>(_setParamListPeriod).InnerXml;
                        pXMLPeriod = XElement.Parse(_pXMLStrPeriod);

                        List<GetOpsTotalWinLossRollingPeriodCodeInByDateResult> __rtnPeriodCodeInList = _dc.GetOpsTotalWinLossRollingPeriodCodeInByDate(pXMLPeriod, ref _rtnCode, ref _msg).ToList();
                        if (AcsUtils.IsOutputMessageOK(_msg, _rtnCode)) {


                            List<Data.WS_OP.OpTableCodeKeyModel> _keyList = new List<Data.WS_OP.OpTableCodeKeyModel>();
                            //mSysTable
                            _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mSysTable", wKey = "SMS_SUNPEOPLE_OPSMAN_URL" });
                            _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mSysTable", wKey = "SMS_SUNPEOPLE_OPSMAN_TOKEN" });
                            _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mSysTable", wKey = "OPS_TOTAL_WINLOSSROLLING_SMS_GROUPID" });

                            if (__rtnPeriodCodeInList != null && __rtnPeriodCodeInList.Count() > 0) {
                                foreach (var item in __rtnPeriodCodeInList) {
                                    _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrencyPeriod", wKey = item.wPeriodCodeIn });
                                }

                            }

                            Data.WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new Data.WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                            _valueRt.pOpTableKeyList = _keyList.ToArray();

                            List<Data.WS_OP.OP_GetValue_GetSMSOperateTableHisResult> _valueList = _os.OP_GetValue_GetSMSOperateTableHis(_valueRt, ref _msg).ToList();
                            if (_msg == "OK") {
                                pDateParam.wOpsManSMSUrl = _valueList.Where(s => s.wKey == "SMS_SUNPEOPLE_OPSMAN_URL" && s.wTableName == "mSysTable").Select(c => c.wValueFirst).FirstOrDefault();
                                pDateParam.wOpsManSMSToken = _valueList.Where(s => s.wKey == "SMS_SUNPEOPLE_OPSMAN_TOKEN" && s.wTableName == "mSysTable").Select(c => c.wValueFirst).FirstOrDefault();
                                pDateParam.wOpsManSMSGroupID = _valueList.Where(s => s.wKey == "OPS_TOTAL_WINLOSSROLLING_SMS_GROUPID" && s.wTableName == "mSysTable").Select(c => c.wValueFirst).FirstOrDefault();

                                List<OpsCurrencyPeriodParamModel> _rateList = new List<OpsCurrencyPeriodParamModel>();
                                List<Data.WS_OP.OP_GetValue_GetSMSOperateTableHisResult> _rtnRateLst = _valueList.Where(s => s.wTableName == "mCurrencyPeriod").ToList();
                                foreach (var item in _rtnRateLst) {
                                    decimal _rate = 0;
                                    decimal.TryParse(item.wValueThird, out _rate);
                                    _rateList.Add(new OpsCurrencyPeriodParamModel() { wPeriodCodeIn = item.wKey, wYearMth = item.wValueFirst, wCurrCode = item.wValueSecond, wFxRate = _rate });
                                }
                                List<OpsTotalWinLossRollingDateParamModel> _setParamList = new List<OpsTotalWinLossRollingDateParamModel>();
                                _setParamList.Add(pDateParam);
                                XElement pXML = null;
                                string _pXMLStr = Transform.ToXML<OpsTotalWinLossRollingDateParamModel>(_setParamList).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);

                                XElement _pRateXML = null;
                                string _pRateXMLStr = Transform.ToXML<OpsCurrencyPeriodParamModel>(_rateList).InnerXml;
                                _pRateXML = XElement.Parse(_pRateXMLStr);
                                _dc.SetProcessOpsTotalWinLossRollingByDateSMS(pXML, _pRateXML, ref _rtnCode, ref _msg);
                            }
                            else {
                                throw new Exception(_msg);
                            }
                        }
                        else {
                            throw new Exception(_msg);
                        }

                    }
                    else {
                        throw new Exception(_msg);
                    }
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Data.AcsUtils.WriteEvtLog("SetOpsTotalWinLossRollingByDateSMS_Error", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetEasyBetDailySMSInfoResult> GetEasyBetDailySMSInfo(DateTime pDate) {
            List<GetEasyBetDailySMSInfoResult> _rtnList = new List<GetEasyBetDailySMSInfoResult>();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetEasyBetDailySMSInfo(pDate).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        //2018-07-10 OP#20440,OPSMAN SMS 的發送次序調整
        public void ReadyTo_OpsTotalWinLossRollingByDateSMS(long pRowID, ref string pIsBeginSMS) {
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(operateconnectionString)) {
                    _dc.ReadyTo_OpsTotalWinLossRollingByDateSMS(pRowID, ref pIsBeginSMS);
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Data.AcsUtils.WriteEvtLog("ReadyTo_OpsTotalWinLossRollingByDateSMS_Error", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetSMSAgentTypeImportResult GetSMSAgentTypeImport(long pRowID) {
            GetSMSAgentTypeImportResult _rtnList = new GetSMSAgentTypeImportResult();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetSMSAgentTypeImport(pRowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetSMSMDMonitorLstResult> GetSMSMDMonitorLst(DateTime pDateTime) {
            List<GetSMSMDMonitorLstResult> _rtn = new List<GetSMSMDMonitorLstResult>();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetSMSMDMonitorLst(pDateTime).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        //GetSMSVIPBirthDayRemind
        public List<GetSMSVIPBirthDayRemindResult> GetSMSVIPBirthDayRemind(XElement pxmlFilter, string pLangCd) {
            List<GetSMSVIPBirthDayRemindResult> _rtn = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtn = _dc.GetSMSVIPBirthDayRemind(pxmlFilter, pLangCd).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public void SetBirthdaySMSStatus(long? pRowId) {
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _dc.SetBirthdaySMSStatus(pRowId);
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetProcessOpTeleBetMonitoringSMS(string pOpStatus, string pOpRefNo, string pTelbCustomerID, string pTableName, int pSeatID) {
            try {
                int? _rtnCode = 0;
                string _msg = string.Empty;
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    Data.WS_OPDB.OperateDbSoapClient _ops = new Data.WS_OPDB.OperateDbSoapClient();
                    Data.WS_OPDB.OPDB_SetOpTeleBetMonitoringTableInfoRt _SetValueRt = new Data.WS_OPDB.OPDB_SetOpTeleBetMonitoringTableInfoRt() {
                        pOpRefNo = pOpRefNo,
                        pTableName = pTableName,
                        pSeatID = pSeatID
                    };
                    _ops.OPDB_SetOpTeleBetMonitoringTableInfo(_SetValueRt, ref _msg);
                    if (_msg == "OK") {
                        Data.WS_OPDB.OPDB_GetValue_GetOpTeleBetMonitoringSMSRt _GetvalueRt = new Data.WS_OPDB.OPDB_GetValue_GetOpTeleBetMonitoringSMSRt() {
                            pOpRefNo = pOpRefNo
                        };

                        List<Data.WS_OPDB.OPDB_GetValue_GetOpTeleBetMonitoringSMSResult> _valueList = _ops.OPDB_GetValue_GetOpTeleBetMonitoringSMS(_GetvalueRt, ref _msg).ToList();
                        if (_msg == "OK") {
                            if (_valueList != null && _valueList.Count > 0) {
                                foreach (Data.WS_OPDB.OPDB_GetValue_GetOpTeleBetMonitoringSMSResult _tempResult in _valueList) {
                                    _tempResult.wOpStatus = pOpStatus;
                                    _tempResult.wTelbCustomerID = pTelbCustomerID;
                                    _tempResult.wTableName = pTableName;
                                    _tempResult.wSeatID = pSeatID;
                                }

                                XElement pXML = null;
                                string _pXMLStr = Transform.ToXML<Data.WS_OPDB.OPDB_GetValue_GetOpTeleBetMonitoringSMSResult>(_valueList).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                _dc.SetProcessOpTeleBetMonitoringSMS(pXML, ref _rtnCode, ref _msg);
                            }
                        }
                    }
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Data.AcsUtils.WriteEvtLog("SetProcessOpTeleBetMonitoringSMS", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSBirthdayReminderResult> GetSMSBirthdayReminder(DateTime pDateTime, int pDaysBeforeBD) {
            List<GetSMSBirthdayReminderResult> _rtn = new List<GetSMSBirthdayReminderResult>();

            try {
                using (SUNERPDataContext _dc = new SUNERPDataContext(SUNERPConnectionString)) {
                    _rtn = _dc.GetSMSBirthdayReminder(pDateTime, pDaysBeforeBD).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public GetSMSPurchase_ReminderResult GetSMSPurchase_Reminder(long pRowID, string pGuid, string pLangCd) {
            GetSMSPurchase_ReminderResult _rtn = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtn = _dc.GetSMSPurchase_Reminder(pRowID, 1, pGuid, pLangCd).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<GetAgentAuthTelByCodeInResult> GetAgentAuthTelByCodeIn(string pAgentCodeIn) {
            List<GetAgentAuthTelByCodeInResult> _rtn = new List<GetAgentAuthTelByCodeInResult>();
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtn = _dc.GetAgentAuthTelByCodeIn(pAgentCodeIn).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public GetSMSDeptRespRoomRemindResult GetSMSDeptRespRoomRemind(long pRowID, string pLangCd) {
            GetSMSDeptRespRoomRemindResult _rtn = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmConnectionString)) {
                    _rtn = _dc.GetSMSDeptRespRoomRemind(pRowID, pLangCd).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetTransferAllTranResult> GetTransferAllTran(string pGuid) {
            List<GetTransferAllTranResult> _rtn = new List<GetTransferAllTranResult>();
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetTransferAllTran(pGuid).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetLineGrpCompanyNameResult> GetLineGrpCompanyName(int pCompNo, string pLineGrp) {
            List<GetLineGrpCompanyNameResult> _rtn = new List<GetLineGrpCompanyNameResult>();
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetLineGrpCompanyName(pCompNo, pLineGrp).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public void SetProcessZoneDayCutOff(string pZoneCd, string pSettleMonth, string pSettleDay, DateTime pCageStartTime) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string _SCMEndPoint = _dc.GetSysTable_ByItemCode("SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();
                    if (!string.IsNullOrEmpty(_SCMEndPoint)) {
                        ZoneDayCutOffRt _rt = new ZoneDayCutOffRt();
                        _rt.zoneCd = pZoneCd;
                        _rt.settleMonth = pSettleMonth;
                        _rt.settleDay = pSettleDay;
                        _rt.cageStartTime = pCageStartTime;

                        string _errorMsg = string.Empty;
                        try {
                            CallApiRpMsg _rtn = Utils.CallApi<CallApiRpMsg>(_SCMEndPoint, "/api/v3/common/zoneDayCutOff", _rt, 5000, Utils.CallApiMethod.PUT);
                            if (_rtn != null && !AcsUtils.IsOutputMessageOK(_rtn.message, _rtn.code)) {
                                _errorMsg = "Call Api zoneDayCutOff Failed:" + "code:" + _rtn.code.ToString() + ((_rtn != null && !string.IsNullOrEmpty(_rtn.message)) ? ("Message:" + _rtn.message) : string.Empty);
                            }
                        }
                        catch (Exception _apiEx) {
                            _errorMsg = "Call Api zoneDayCutOff Failed:" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                        }
                        if (!string.IsNullOrEmpty(_errorMsg)) {
                            throw new Exception(_errorMsg);
                        }
                    }
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Data.AcsUtils.WriteEvtLog("SetProcessZoneDayCutOff", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranSectionTempResult> GetOperateTranSectionTemp(long pOperateTranDtlRID) {
            List<GetOperateTranSectionTempResult> _rtn = new List<GetOperateTranSectionTempResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(operateconnectionString)) {
                    _rtn = _dc.GetOperateTranSectionTemp(pOperateTranDtlRID).ToList();
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<WS_OP.OP_GetLineGrpCompanyNameResult> OP_GetLineGrpCompanyName(int pCompNo, string pLineGrp) {
            string _msg = string.Empty;
            WS_OP.OP_GetLineGrpCompanyNameRt _rt = new WS_OP.OP_GetLineGrpCompanyNameRt() {
                pCompNo = pCompNo,
                pLineGrp = pLineGrp
            };
            WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
            return _os.OP_GetLineGrpCompanyName(_rt, ref _msg).ToList();
        }

        public List<RollsMary.Share.Models.SMS.SMSResultModel> SetTransferSMS_Operate(RollsMary.Data.RequestModels.SMSOperateDb.SetTransferSMSRt pRt, ref string pMsg, bool pIsSMSResend = false, bool pIsSMSPreview = false) {
            List<string> _rtnStrList = new List<string>();
            List<RollsMary.Share.Models.SMS.SMSResultModel> _rtnSMSList = new List<RollsMary.Share.Models.SMS.SMSResultModel>();
            RollsMary.Share.Models.SMS.SMSResultModel _SMSResultModel = new Share.Models.SMS.SMSResultModel();
            string _checkStep = "0";
            try {
                using (SMSEngineCore _se = new SMSEngineCore()) {
                    using (OperateDbDataContext _dc = new OperateDbDataContext(operateconnectionString)) {
                        string _lang = "zh-TW";
                        string _custlang = "zh-TW";
                        SMSEbola _SMSEbola;
                        SMSEbola _ReturnSMSEbola;
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<SMSStage1Model> _l1List = new List<SMSStage1Model>();
                        List<SMSStage2Model> _l2List = new List<SMSStage2Model>();
                        List<SMSStage3Model> _l3List = new List<SMSStage3Model>();
                        TemplateType _smsEbolaTemplateType = new TemplateType();
                        string _smsTemplateType = "";
                        RecipientType _smsRecipientType = new RecipientType();
                        string _smsEbolaKey = "";
                        WS_OP.OP_GetAgent_ByKeyResult _agent = new WS_OP.OP_GetAgent_ByKeyResult();
                        object _smsDataObj = new object();
                        string _smsType = pRt.pSMSType.ToString();
                        List<SMSEbola> _SMSList = new List<SMSEbola>();
                        List<WS_OP.OP_GetAgentLevelLst_ByAgentCodeInResult> _AgentLevelLstList = new List<WS_OP.OP_GetAgentLevelLst_ByAgentCodeInResult>();

                        List<eSMSTelDtl> _SMSTelDtl = new List<eSMSTelDtl>();
                        //List<WS_OP.OP_GetUsrSMSTelResult> _UsrSMSTelList = new List<WS_OP.OP_GetUsrSMSTelResult>();
                        List<WS_OP.OP_GetUsrSMSTel_ForManageResult> _ManageSMSTelList = new List<WS_OP.OP_GetUsrSMSTel_ForManageResult>();
                        //Operate
                        //股東, 管理層，來貨人, 注：目前股東&管理層從Db取得的數據是一樣的
                        Share.Models.SMS.SMSOperateCustStatusModel _OperateCustShareStatus = new SMSOperateCustStatusModel();
                        Share.Models.SMS.SMSOperateCustStatusModel _OperateCustAdminStatus = new SMSOperateCustStatusModel();
                        Share.Models.SMS.SMSOperateCustStatusModel _OperateCustIntroduceStatus = new SMSOperateCustStatusModel();
                        List<Share.Models.SMS.SMSOperateShareTelModel> _OperateShareTelLst = new List<SMSOperateShareTelModel>();
                        List<GetOpSMSShareTotalAmtResult> _OpSMSShareTotalAmtList = new List<GetOpSMSShareTotalAmtResult>();
                        SMSOperateShareTelModel _OpsManTel = new SMSOperateShareTelModel();
                        List<string> ManageSMSTypeList = new List<string>();
                        string _custWrittenLang = "zh-TW";
                        string _OpsManWrittenLang = "zh-TW";
                        string _telStr = "";
                        string _isEnable_OperateShareSMS_NewSeqNo = "N";
                        switch (pRt.pSMSType) {
                            case SMSTemplateType.SMS_OPERATE_RM_OPEN:
                            case SMSTemplateType.SMS_OPERATE_RM_OPENCONT:
                            case SMSTemplateType.SMS_OPERATE_RM_CLOSE:
                            case SMSTemplateType.SMS_OPERATE_RM_CLOSECONT:
                            case SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL:
                            case SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU:
                            case SMSTemplateType.SMS_OPERATE_RM_UPRATIO:
                                #region SMS_OPERATE_RM_OPEN || SMS_OPERATE_RM_OPENCONT || SMS_OPERATE_RM_CLOSE || SMS_OPERATE_RM_CLOSECONT || SMS_OPERATE_RM_ADDCAPITAL || SMS_OPERATE_RM_SETTLE_CU || SMS_OPERATE_RM_UPRATIO     

                                List<GetSMSOperateCustStatusResult> _operateCustStatusList = new List<GetSMSOperateCustStatusResult>();
                                if (pIsSMSResend) {
                                    _operateCustStatusList = _dc.GetSMSOperateCustStatus_Resend(pRt.pSMSType.ToString(), pRt.pRowID, pRt.pSectionNo, pRt.pIsUpdateRatio).Select(s => s.CastWithPropertyNames<GetSMSOperateCustStatusResult>()).ToList();
                                }
                                else {
                                    _operateCustStatusList = _dc.GetSMSOperateCustStatus(pRt.pSMSType.ToString(), pRt.pRowID, pRt.pSectionNo, pRt.pIsUpdateRatio).ToList();
                                }

                                _OpSMSShareTotalAmtList = _dc.GetOpSMSShareTotalAmt(pRt.pSMSType.ToString(), pRt.pRowID, pRt.pSectionNo, pRt.pIsUpdateRatio).ToList();

                                _checkStep = "1";
                                _OperateCustAdminStatus = _operateCustStatusList.Where(s => s.wRecipientType == (int)RecipientType.MANAGEMENT).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSOperateCustStatusModel>()).FirstOrDefault();
                                _checkStep = "2";
                                _OperateCustShareStatus = _operateCustStatusList.Where(s => s.wRecipientType == (int)RecipientType.MANAGEMENT).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSOperateCustStatusModel>()).FirstOrDefault();
                                _checkStep = "3";
                                _OperateCustShareStatus.wRecipientType = (int)RecipientType.SHARE;
                                _OperateCustIntroduceStatus = _operateCustStatusList.Where(s => s.wRecipientType == (int)RecipientType.INTRODUCER).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSOperateCustStatusModel>()).FirstOrDefault();
                                _checkStep = "4";
                                UpdateOpValue_SMSOperateCustStatus(ref _OperateCustShareStatus);
                                UpdateOpValue_SMSOperateCustStatus(ref _OperateCustAdminStatus);
                                UpdateOpValue_SMSOperateCustStatus(ref _OperateCustIntroduceStatus);
                                _checkStep = "4.5";
                                //營運管理的管理層出碼本金跟著來貨人
                                _OperateCustAdminStatus.wOnTableCapitalAmt = _OperateCustIntroduceStatus.wOnTableCapitalAmt;
                                _OperateCustAdminStatus.wOnTableCapitalAmtHKD = _OperateCustIntroduceStatus.wOnTableCapitalAmtHKD;

                                _OperateShareTelLst = GetSMSOperateShareTelLst(pRt.pSMSType.ToString(), pRt.pRowID, pRt.pSectionNo, pRt.pIsUpdateRatio, pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO ? pRt.pDelCompRIDLst : null, ref pMsg, pIsSMSResend).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSOperateShareTelModel>()).ToList();

                                string _msg = string.Empty;
                                _agent = _os.OP_GetAgent_ByKey(new WS_OP.OP_GetAgent_ByKeyRt() { pAgentCodeIn = _OperateCustShareStatus.wIntroducerCodeIn }, ref _msg).FirstOrDefault();
                                _OpsManWrittenLang = _agent.wWrittenLang;//為了send manage sms for sunpeople opsman   R#39820 營運管理 層訊息發送到OPSMAN
                                _smsEbolaKey = "opstatus";
                                _AgentLevelLstList = _os.OP_GetAgentLevelLst_ByAgentCodeIn(new WS_OP.OP_GetAgentLevelLst_ByAgentCodeInRt() { pAgentCodeIn = pRt.pAgentCodeIn }, ref pMsg).ToList();
                                List<WS_OP.OP_GetSysTable_ByItemCodeResult> _sysTableLst = _os.OP_GetSysTable_ByItemCode(new WS_OP.OP_GetSysTable_ByItemCodeRt() { pItemCode = "IS_ENABLE_OPERATESHARESMS_NEWSEQNO" }, ref pMsg).ToList();
                                if (_sysTableLst != null && _sysTableLst.Count > 0) {
                                    _isEnable_OperateShareSMS_NewSeqNo = _sysTableLst.Select(s => s.wValue).FirstOrDefault();
                                }
                                _checkStep = "5";
                                switch (pRt.pSMSType) {
                                    case SMSTemplateType.SMS_OPERATE_RM_OPEN:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_OPEN;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_OPEN;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_OPENCONT:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_OPENCONT;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_OPENCONT;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_CLOSE:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_CLOSE;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_CLOSECONT:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_CLOSECONT;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_SETTLE_CU;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_UPRATIO:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_UPRATIO;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_UPRATIO;
                                        break;
                                }

                                _smsRecipientType = RecipientType.INTRODUCER;
                                _smsDataObj = _OperateCustIntroduceStatus;
                                break;
                                #endregion
                                //}
                        }
                        #region set sms ebola
                        GetSMSLvlTemplateMarry(_smsTemplateType.ToString(), (int)_smsRecipientType, _lang, ref _l1List, ref _l2List, ref _l3List);
                        _se.SetRules(_l1List, _l2List, _l3List);
                        #region Global
                        SMSGlobalModel _globalModel = new SMSGlobalModel();
                        List<WS_OP.OP_GetCompEnquiryTelResult> CompEnquiryTelLst = new List<WS_OP.OP_GetCompEnquiryTelResult>();
                        string _globalKey = "Global";
                        _globalModel.wLineGrpCompCName = pRt.pCageCName;
                        _globalModel.wLineGrpCompEName = pRt.pCageEName;
                        CompEnquiryTelLst = _os.OP_GetCompEnquiryTel(new WS_OP.OP_GetCompEnquiryTelRt() { pCompNo = pRt.pCompNo }, ref pMsg).ToList();
                        if (CompEnquiryTelLst.Count > 0) {
                            foreach (WS_OP.OP_GetCompEnquiryTelResult enquiryTel in CompEnquiryTelLst) {
                                _globalModel.wEnquiryTel += (string.IsNullOrEmpty(_globalModel.wEnquiryTel) ? "" : ",") + enquiryTel.wTel;
                            }
                        }
                        else
                            _globalModel.wEnquiryTel = "";
                        #endregion
                        ManageSMSTypeList.Add(_smsType);
                        _checkStep = "6";
                        _SMSEbola = new SMSEbola() {
                            Lang = _lang,//pRt.bLang,
                            TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                            RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                        };
                        List<SMSMessage> _smsMessage = new List<SMSMessage>();
                        //只發送Agent & Customer, 不發送上線
                        //包管理層
                        /*
                        使用 SetBeforeProcessSMS(_agent, _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, ref pMsg); 發送SMS
                        _rtnStrList[0] 系統顯示給職員用的中文MSG
                        _smsMessage 不同語言 的 MSG內容
                        _SMSTelDtl 不同電話使用 的 語言
                         */
                        string _CHN_Msg = "";
                        //上線FLOW: Send agent, 上線, 管理層 SMS
                        #region 上線FLOW: Send agent, 上線, 管理層 SMS         
                        bool _isDirectlyInvolved = true;
                        int _smsLevel = 1;
                        //營運管理訊息
                        #region 營運管理訊息
                        if (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPEN || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPENCONT ||
                                            pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSECONT ||
                                            pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU
                                            || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO) {
                            foreach (Share.Models.SMS.SMSOperateShareTelModel _tel in _OperateShareTelLst) {
                                if (_tel.rowID != 999999) {
                                    if (_tel.wIsManagement == "Y" && (pRt.pSMSType != SMSTemplateType.SMS_OPERATE_RM_UPRATIO || (pRt.pRatioChgCompIDLst != null && pRt.pRatioChgCompIDLst.Contains(_tel.wOperateCompRID ?? 0)))) {

                                        if (pRt.pSMSType != SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU) {
                                            if (!_OperateCustAdminStatus.wIsNeedSendAdmin) {
                                                continue;
                                            }
                                            GetSMSLvlTemplateMarry(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, _lang, ref _l1List, ref _l2List, ref _l3List);
                                            _se.SetRules(_l1List, _l2List, _l3List);

                                            _SMSEbola = new SMSEbola() {
                                                Lang = "zh-TW",
                                                TemplateType = _smsEbolaTemplateType,
                                                RecipientType = RecipientType.MANAGEMENT,
                                            };
                                            _OperateCustShareStatus.wWrittenLang = __Lang.HKG;
                                            _OperateCustAdminStatus.wIsNewOpen = _tel.wIsNewOpen;
                                            _SMSEbola.Data.Add("opstatus", _OperateCustAdminStatus);
                                            _SMSEbola.Data.Add("telRec", _tel);
                                            _SMSEbola.Data.Add(_globalKey, _globalModel);
                                            _SMSEbola = _se.SMSEngineProcess(
                                            _SMSEbola
                                            , null);
                                            _checkStep = "7";
                                            _rtnStrList = new List<string>();
                                            _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);
                                            _smsMessage.Add(new SMSMessage { wLang = __Lang.HKG, wMessage = _rtnStrList[0] });
                                            //_ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                                            //_ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, _smsType, _ForeignCustStatus.wAgentCodeIn, pRt.pCompNo).ToList();
                                            _OpsManTel = _tel;//為了send manage sms for sunpeople opsman   R#39820 營運管理 層訊息發送到OPSMAN
                                            _telStr = "";
                                            _SMSTelDtl = new List<eSMSTelDtl>();

                                            string[] _operateTelLst = _tel.wTelSMS.Split(',');
                                            foreach (string _operateTel in _operateTelLst) {
                                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _operateTel });
                                                if (!string.IsNullOrEmpty(_telStr))
                                                    _telStr += ", \r\n";
                                                _telStr += _operateTel;
                                            }
                                            if (!pIsSMSPreview) {       //Task #35272 營運重發 增加預覽功能 20170816
                                                SetBeforeProcessSMS_Operate(new WS_OP.OP_GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                            }
                                            else {
                                                //2017-08-17 預覽需要顯示到
                                                _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                                _SMSResultModel.wAgentCName = _agent.wCName;
                                                _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                                _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                                _SMSResultModel.wAgentEName = _agent.wEName;
                                                _SMSResultModel.wTelNo = _telStr;
                                                _SMSResultModel.wMessage = _rtnStrList[0];
                                                _rtnSMSList.Add(_SMSResultModel);
                                            }

                                            //string _a = _esms.DebugStageList.Last().Str.ToString();
                                        }
                                    }
                                }
                            }
                        }
                        #endregion
                        Share.Models.SMS.SMSOperateShareTelModel _telRec = new SMSOperateShareTelModel();

                        //loop 上線以生成SMS
                        string _finalBPlayAgentPortionStr = string.Empty;

                        foreach (SMSOperateShareTelModel _opTel in _OperateShareTelLst) {
                            try {
                                if (_opTel.wOperateCompRID == 999999 || string.IsNullOrEmpty(_opTel.wAgentCodeIn) || //沒戶口的管理層不需要發給股東
                                    (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO && _opTel.wType == "S" && (pRt.pRatioChgCompIDLst == null || !pRt.pRatioChgCompIDLst.Contains(_opTel.wOperateCompRID ?? 0))) ||
                                    ((pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSECONT) && pRt.pIsUpdateRatio == true && _opTel.wType != "S")//要求修改佔成時的離場，來貨人不需要收，Task #26335
                                    ) {
                                    continue;
                                }
                                if (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU && _opTel.wType == "S") { continue; }

                                _telRec = _opTel;
                                /*
                                _smsMessage 不同語言 的 MSG內容
                                _SMSTelDtl 不同電話使用 的 語言
                                 */
                                // S is 股東 ,I is 交貨人

                                _SMSTelDtl = new List<eSMSTelDtl>();
                                _smsMessage = new List<SMSMessage>();

                                //_lang = "zh-TW";
                                //股東
                                RecipientType _recipientType = RecipientType.INTRODUCER;
                                if (_telRec.wType == "S") {
                                    _recipientType = RecipientType.SHARE;
                                    _OperateCustShareStatus.wIsNewOpen = _opTel.wIsNewOpen;
                                    //R#41059,OP#11281營運新食貨公司獨立處理場次, 從修改佔成開始算場次 2017-12-28
                                    //if (_isEnable_OperateShareSMS_NewSeqNo == "Y") {
                                    //    if ((_opTel.wNewSeqNo ?? 0) > 0) {
                                    //        _OperateCustShareStatus.wSeqNo = _opTel.wNewSeqNo;
                                    //    }
                                    //}
                                    if (_OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Count() > 0) {//R#38527 2017-10-13佔成公司的股東總轉碼和總上下數需要跟單個公司修改佔成開始算
                                        _OperateCustShareStatus.wTotalRolling = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalRolling ?? 0).FirstOrDefault();
                                        _OperateCustShareStatus.wTotalRollingHKD = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalRollingHKD ?? 0).FirstOrDefault();
                                        _OperateCustShareStatus.wTotalRollingHKD_Comp = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalRollingHKD_Comp ?? 0).FirstOrDefault();
                                        _OperateCustShareStatus.wTotalWinLoss = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalWinLoss ?? 0).FirstOrDefault();
                                        _OperateCustShareStatus.wTotalWinLossHKD = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalWinLossHKD ?? 0).FirstOrDefault();
                                        _OperateCustShareStatus.wTotalWinLossHKD_Comp = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalWinLossHKD_Comp ?? 0).FirstOrDefault();

                                        //2020-1-7 R#61966,OP#27923 營運新增及修改問題，股東的SMS有修改佔成或者是新加入的公司，金額和場次全部Reset，佔成不變的公司，不發離場和開場訊息，如果有加彩，發加彩訊息
                                        if (_isEnable_OperateShareSMS_NewSeqNo == "Y") {
                                            _OperateCustShareStatus.wCapitalSMSStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wCapitalSMSStr).FirstOrDefault();
                                            _OperateCustShareStatus.wCapitalSMS_HKDStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wCapitalSMS_HKDStr).FirstOrDefault();
                                            _OperateCustShareStatus.wCapitalSMS_HKD_CompStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wCapitalSMS_HKD_CompStr).FirstOrDefault();
                                            _OperateCustShareStatus.wOpenAmountSMSStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wOpenAmountSMSStr).FirstOrDefault();
                                            _OperateCustShareStatus.wOpenAmountSMS_HKDStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wOpenAmountSMS_HKDStr).FirstOrDefault();
                                            _OperateCustShareStatus.wOpenAmountSMS_HKD_CompStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wOpenAmountSMS_HKD_CompStr).FirstOrDefault();
                                            _OperateCustShareStatus.wSeqNo = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wCompSeqNo ?? 0).FirstOrDefault();
                                            _OperateCustShareStatus.wIsNewOpen = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wIsNewOpen).FirstOrDefault();
                                            _OperateCustShareStatus.wIsNeedSend = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wIsNeedSend ?? false).FirstOrDefault();
                                        }
                                    }
                                    _smsDataObj = _OperateCustShareStatus;
                                    //先Check是否需要發送
                                    if (!_OperateCustShareStatus.wIsNeedSend) {
                                        continue;
                                    }
                                }
                                else {
                                    //來貨人  
                                    _recipientType = RecipientType.INTRODUCER;
                                    _smsDataObj = _OperateCustIntroduceStatus;
                                    //先Check是否需要發送
                                    if (!_OperateCustIntroduceStatus.wIsNeedSend) {
                                        continue;
                                    }
                                }



                                GetSMSLvlTemplateMarry(_smsTemplateType.ToString(), (int)_recipientType, _lang, ref _l1List, ref _l2List, ref _l3List);
                                _se.SetRules(_l1List, _l2List, _l3List);

                                _SMSEbola = new SMSEbola() {
                                    Lang = _lang,//pRt.bLang,
                                    TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                    RecipientType = _recipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                };

                                //注： 股東S,  SMS_OPERATE_SETTLE_CU不發送.
                                if (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPEN || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPENCONT ||
                                       pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSECONT ||
                                       pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL || (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU && _telRec.wType == "I")
                                       || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO) {
                                    (_smsDataObj as SMSOperateCustStatusModel).wWrittenLang = _telRec.wSMSLanguage;
                                    //if (!string.IsNullOrEmpty(_telRec.wRemark) || (_telRec.wType == "S" && _telRec.wIsManagement == "N")) {
                                    //    (_smsDataObj as SMSOperateCustStatusModel).wRemark = _telRec.wRemark;
                                    //}

                                    _SMSEbola.Data.Add("telRec", _telRec);
                                }

                                _SMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);

                                _SMSEbola.Data.Add(_globalKey, _globalModel);

                                //wCageName
                                _SMSEbola = _se.SMSEngineProcess(
                                    _SMSEbola
                                    , null);
                                _checkStep = "8";
                                _rtnStrList = new List<string>();
                                _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);

                                //加入訊息到 _smsMessage
                                if (_telRec.wSMSLanguage == "CHN") {
                                    _CHN_Msg = ChineseConverter.Convert(_SMSEbola.DebugStageList.Last().Content, ChineseConversionDirection.TraditionalToSimplified);
                                    _smsMessage.Add(new SMSMessage { wLang = _telRec.wSMSLanguage, wMessage = _CHN_Msg });
                                }
                                else {
                                    _smsMessage.Add(new SMSMessage { wLang = _telRec.wSMSLanguage, wMessage = _SMSEbola.DebugStageList.Last().Content });
                                }

                                //loop上線之戶口
                                _agent = _os.OP_GetAgent_ByKey(new WS_OP.OP_GetAgent_ByKeyRt() { pAgentCodeIn = _telRec.wAgentCodeIn }, ref pMsg).FirstOrDefault();

                                //如果戶口人語言不是中文, 沒有中文語言MSG, 要GEN 中文 系統顯示用
                                #region
                                if (_lang != "zh-TW") {
                                    _lang = "zh-TW";

                                    GetSMSLvlTemplateMarry(_smsTemplateType.ToString(), (int)_smsRecipientType, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                    _se.SetRules(_l1List, _l2List, _l3List);

                                    _ReturnSMSEbola = new SMSEbola() {
                                        Lang = _lang,//pRt.bLang,
                                        TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                        RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                    };


                                    if (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPEN || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPENCONT ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSECONT ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO) {
                                        _ReturnSMSEbola.Data.Add("telRec", _telRec);
                                        _OperateCustShareStatus.wWrittenLang = __Lang.HKG;
                                    }

                                    _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                    _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                    _ReturnSMSEbola = _se.SMSEngineProcess(
                                       _ReturnSMSEbola
                                       , null);
                                    _checkStep = "9";
                                    _rtnStrList = new List<string>();
                                    _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                }
                                #endregion
                                //股東不發給戶口的電話了,直接發給營運公司股東上填的電話 2017-03-08
                                //_UsrSMSTelList = new List<WS_OP.OP_GetUsrSMSTelResult>();
                                //_telStr = "";
                                //WS_OP.OP_GetUsrSMSTelRt _usrSMSTel = new WS_OP.OP_GetUsrSMSTelRt() {
                                //    pAgentCodeIn = _agent.wAgentCodeIn,
                                //    pCustomerRid = 0,
                                //    pType = __SMSUserType.Agent,
                                //    pUserLineGrp = "",
                                //    pSMSType = _smsType
                                //};
                                //_UsrSMSTelList = _os.OP_GetUsrSMSTel(_usrSMSTel, ref pMsg).ToList();
                                //foreach (WS_OP.OP_GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                //    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _telRecord.wTel });
                                //    if (!string.IsNullOrEmpty(_telStr))
                                //        _telStr += ", \r\n";
                                //    _telStr += _telRecord.wTel;
                                //}

                                //股東不發給戶口的電話了,直接發給營運公司股東上填的電話 2017-03-08
                                _telStr = "";
                                string[] _operateTelLst = _opTel.wTelSMS.Split(',');
                                foreach (string _operateTel in _operateTelLst) {
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _operateTel });
                                    if (!string.IsNullOrEmpty(_telStr))
                                        _telStr += ", \r\n";
                                    _telStr += _operateTel;
                                }

                                #region check send sms
                                bool smsSend = true;

                                #endregion check send sms
                                _checkStep = "10";
                                if (smsSend) {
                                    if (!pIsSMSPreview) {
                                        SetBeforeProcessSMS_Operate(_agent, _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Agent, pRt.pPreviewMode, ref pMsg);
                                    }

                                    _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                    _SMSResultModel.wAgentCName = _agent.wCName;
                                    _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                    _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                    _SMSResultModel.wAgentEName = _agent.wEName;
                                    _SMSResultModel.wTelNo = _telStr;
                                    _SMSResultModel.wMessage = _rtnStrList[0];
                                    _rtnSMSList.Add(_SMSResultModel);

                                }
                                //管理層, 只收取LEVEL 3 的上線SMS 
                                if (_agent.wAgentLevel == 3) {
                                    #region 管理層 Template
                                    GetSMSLvlTemplateMarry(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                    _se.SetRules(_l1List, _l2List, _l3List);

                                    _ReturnSMSEbola = new SMSEbola() {
                                        Lang = "zh-TW",//pRt.bLang,
                                        TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                        RecipientType = RecipientType.MANAGEMENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                    };
                                    if (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPEN || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPENCONT ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSECONT ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO) {
                                        _ReturnSMSEbola.Data.Add("telRec", _telRec);
                                    }
                                    _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                    _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                    _ReturnSMSEbola = _se.SMSEngineProcess(
                                       _ReturnSMSEbola
                                       , null);
                                    _checkStep = "11";
                                    _rtnStrList = new List<string>();
                                    _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                    #endregion 管理層 Template
                                    foreach (string _manageSMSType in ManageSMSTypeList) {
                                        //SEARCH SMS 有管理層
                                        List<WS_OP.OP_GetUsrSMSGroupBySMSTypeResult> _GetUsrSMSGroupBySMSTypeLst = new List<WS_OP.OP_GetUsrSMSGroupBySMSTypeResult>();
                                        WS_OP.OP_GetUsrSMSGroupBySMSTypeRt _usrSMSGroupBySMSTypeRt = new WS_OP.OP_GetUsrSMSGroupBySMSTypeRt() {
                                            pType = __SMSUserType.Management,
                                            pCompNo = 0,
                                            pSMSType = _manageSMSType
                                        };

                                        _GetUsrSMSGroupBySMSTypeLst = _os.OP_GetUsrSMSGroupBySMSType(_usrSMSGroupBySMSTypeRt, ref pMsg).ToList();// _dc.GetUsrSMSGroupBySMSType(__SMSUserType.Management, 0, _manageSMSType).ToList();
                                                                                                                                                 //如有管理層
                                        if (_GetUsrSMSGroupBySMSTypeLst.Count > 0) {
                                            //管理層電話, 如果有2個管理層, 會所以管理層及電話以一個header 生成
                                            _ManageSMSTelList = new List<WS_OP.OP_GetUsrSMSTel_ForManageResult>();
                                            WS_OP.OP_GetUsrSMSTel_ForManageRt _usrSMSTel_ForManage = new WS_OP.OP_GetUsrSMSTel_ForManageRt() {
                                                pUserLineGrp = pRt.pLineGrp,
                                                pSMSType = _manageSMSType,
                                                pLvlAgentCodeIn = _agent.wAgentCodeIn,
                                                pCompNo = pRt.pCompNo
                                            };
                                            _ManageSMSTelList = _os.OP_GetUsrSMSTel_ForManage(_usrSMSTel_ForManage, ref pMsg).ToList();// _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, _manageSMSType, _agent.wAgentCodeIn, pRt.pCompNo).ToList();
                                            _telStr = "";
                                            _SMSTelDtl = new List<eSMSTelDtl>();
                                            foreach (WS_OP.OP_GetUsrSMSTel_ForManageResult _telRecord in _ManageSMSTelList) {
                                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = __Lang.HKG, wTelNo = _telRecord.wTel });
                                                if (!string.IsNullOrEmpty(_telStr))
                                                    _telStr += ", \r\n";
                                                _telStr += _telRecord.wTel;
                                            }
                                            _smsMessage = new List<SMSMessage>();
                                            _smsMessage.Add(new SMSMessage { wLang = "HKG", wMessage = _rtnStrList[0] });

                                            if (!pIsSMSPreview) {
                                                SetBeforeProcessSMS_Operate(new WS_OP.OP_GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                            }
                                            else {
                                                //2017-08-17 預覽需要顯示到
                                                _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                                _SMSResultModel.wAgentCName = _agent.wCName;
                                                _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                                _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                                _SMSResultModel.wAgentEName = _agent.wEName;
                                                _SMSResultModel.wTelNo = _telStr;
                                                _SMSResultModel.wMessage = _rtnStrList[0];
                                                _rtnSMSList.Add(_SMSResultModel);
                                            }

                                        }
                                    }
                                }
                                _isDirectlyInvolved = false;

                                pMsg = "";


                            }
                            catch (Exception _ex) {
                                //AcsUtils.WriteEvtLog("", _ex);
                                WriteEvtLog("", "SMSInfo", new Exception(pRt.pRowID + " " + pRt.pSMSType.ToString() + " " + _ex.Message + " STEP " + _checkStep), "");
                            }
                            finally {
                                _smsLevel++;
                            }
                        } // End _SMSLineIOUOutstanding foreach


                        //Begin send manage sms for sunpeople opsman   R#39820 營運管理 層訊息發送到OPSMAN
                        if (_OperateCustAdminStatus.wIsNeedSendAdmin) {
                            _OperateCustAdminStatus.wIsNewOpen = "N";
                            _OperateCustAdminStatus.wIsOpsMan = "Y";//2017-11-15 R#39820,營運管理層訊息發送到OpsMAN（營運幫SunPeople）
                            if (_OpsManTel.wIsManagement != "Y") { //表示前面不需要髮給管理層,但是需要髮給OPSMAN,所以需要重新Get管理層的訊息
                                List<GetSMSOperateManageTelLstResult> _manageResultLst = _dc.GetSMSOperateManageTelLst(pRt.pRowID, pRt.pSectionNo).ToList();
                                if (_manageResultLst != null && _manageResultLst.Count > 0) {
                                    //暫時隻有下面的几個Field需要賦值
                                    GetSMSOperateManageTelLstResult _manageResult = _manageResultLst.First();
                                    _OpsManTel.wType = _manageResult.wType;
                                    _OpsManTel.wIsManagement = _manageResult.wIsManagement;
                                    _OpsManTel.wCompPortionStr = _manageResult.wCompPortionStr;
                                    _OpsManTel.wNewSeqNo = _manageResult.wNewSeqNo;
                                }
                            }
                            GetSMSLvlTemplateMarry(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, _lang, ref _l1List, ref _l2List, ref _l3List);
                            _se.SetRules(_l1List, _l2List, _l3List);

                            _SMSEbola = new SMSEbola() {
                                Lang = "zh-TW",
                                TemplateType = _smsEbolaTemplateType,
                                RecipientType = RecipientType.MANAGEMENT,
                            };
                            _SMSEbola.Data.Add("opstatus", _OperateCustAdminStatus);
                            _SMSEbola.Data.Add("telRec", _OpsManTel);
                            _SMSEbola.Data.Add(_globalKey, _globalModel);
                            _SMSEbola = _se.SMSEngineProcess(
                            _SMSEbola
                            , null);
                            _checkStep = "12";
                            _rtnStrList = new List<string>();
                            _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);
                            _smsMessage = new List<SMSMessage>();
                            _smsMessage.Add(new SMSMessage { wLang = __Lang.HKG, wMessage = _rtnStrList[0] });
                            //_ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                            //_ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, _smsType, _ForeignCustStatus.wAgentCodeIn, pRt.pCompNo).ToList();
                            _telStr = "";
                            _SMSTelDtl = new List<eSMSTelDtl>();

                            string _OpsManGroupID = string.Empty;
                            WS_OP.OP_GetSysTable_ByItemCodeRt _GetSysTable_ByItemCodeRt = new WS_OP.OP_GetSysTable_ByItemCodeRt() { pItemCode = "SMS_SUNPEOPLE_OPSMAN_GROUPID" };
                            _OpsManGroupID = _os.OP_GetSysTable_ByItemCode(_GetSysTable_ByItemCodeRt, ref pMsg).ToList().Select(s => s.wValue).FirstOrDefault();
                            if (!string.IsNullOrEmpty(_OpsManGroupID)) {
                                string[] _operateTelLst = _OpsManGroupID.Split(',');
                                foreach (string _operateTel in _operateTelLst) {
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _OpsManWrittenLang, wTelNo = _operateTel, wIsSunPeople = 'A' });
                                    if (!string.IsNullOrEmpty(_telStr))
                                        _telStr += ", \r\n";
                                    _telStr += _operateTel;
                                }
                                if (!pIsSMSPreview) {       //Task #35272 營運重發 增加預覽功能 20170816
                                    SetBeforeProcessSMS_Operate(new WS_OP.OP_GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                }
                                else {
                                    //2017-08-17 預覽需要顯示到
                                    _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                    _SMSResultModel.wAgentCName = string.Empty;//_agent.wCName;
                                    _SMSResultModel.wAgentCodeIn = string.Empty;//_agent.wAgentCodeIn;
                                    _SMSResultModel.wAgentCode = string.Empty;//_agent.wAgentCode;
                                    _SMSResultModel.wAgentEName = string.Empty;//_agent.wEName;
                                    _SMSResultModel.wTelNo = _telStr;
                                    _SMSResultModel.wMessage = _rtnStrList[0];
                                    _rtnSMSList.Add(_SMSResultModel);
                                }
                            }
                        }
                        //End send manage sms for sunpeople opsman


                        //Begin 2018-07-04 OP#20377,營運管理層報數實時用新格式 #19876 發送到group,不需要發加彩
                        string[] _SMSTypeToOpsMan = {SMSTemplateType.SMS_OPERATE_RM_OPEN, SMSTemplateType.SMS_OPERATE_RM_OPENCONT,
                                                     SMSTemplateType.SMS_OPERATE_RM_CLOSE,SMSTemplateType.SMS_OPERATE_RM_CLOSECONT,
                                                     SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU};
                        if (_SMSTypeToOpsMan.Contains(pRt.pSMSType) && (_OperateCustAdminStatus.wIsNeedSendAdmin || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU) && !pIsSMSPreview) {
                            _dc.SetProcessOperateSMSToOpsMan(_OperateCustIntroduceStatus.wRefNo, ref pMsg);
                        }
                        //End 2018-07-04 OP#20377

                        #endregion
                        #endregion set sms ebola

                    }
                }

                return _rtnSMSList;
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                WriteEvtLog("", "SMSInfo", new Exception(pRt.pRowID + " " + pRt.pSMSType.ToString() + " " + _ex.Message + " STEP " + _checkStep), "");
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// 更新SMSOperateCustStatus在RollsMary的Db
        /// </summary>
        /// <param name="pSMSOp"></param>
        private void UpdateOpValue_SMSOperateCustStatus(ref Share.Models.SMS.SMSOperateCustStatusModel pSMSOp) {
            if (pSMSOp != null) {

                WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                List<Share.Models.OpTableCodeKeyModel> _list = new List<Share.Models.OpTableCodeKeyModel>();
                //mCurrency
                _list.Add(new Share.Models.OpTableCodeKeyModel() { wKey = pSMSOp.wCapitalCurrCode, wTableName = OpValue_Table_SMSOpCust.mCurrency.ToString() });
                //mCurrency_m2
                _list.Add(new Share.Models.OpTableCodeKeyModel() { wKey = pSMSOp.wCustCurrCode, wTableName = OpValue_Table_SMSOpCust.mCurrency_m2.ToString() });
                //mCurrency_m3
                _list.Add(new Share.Models.OpTableCodeKeyModel() { wKey = pSMSOp.wSettleCurrCode, wTableName = OpValue_Table_SMSOpCust.mCurrency_m3.ToString() });

                //mCustomer  R#32100 轉mCustomer table到RollsMary_Operate 20170531
                // _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wCustomerRID.ToString(), wTableName = OpValue_Table_SMSOpCust.mCustomer.ToString() });

                //mUsr
                _list.Add(new Share.Models.OpTableCodeKeyModel() { wKey = pSMSOp.wUpdByRowID.ToString(), wTableName = OpValue_Table_SMSOpCust.mUsr.ToString() });

                //mUsr_m2
                //_list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wFollowStaff, wTableName = OpValue_Table_SMSOpCust.mFollow.ToString() });

                //mLookup 用回RollsMary_Operate裡面的mLookUp
                _list.Add(new Share.Models.OpTableCodeKeyModel() { wKey = pSMSOp.wGameSite, wTableName = OpValue_Table_SMSOpCust.mLookup.ToString() });


                //mLookup 用回RollsMary_Operate裡面的mLookUp
                _list.Add(new Share.Models.OpTableCodeKeyModel() { wKey = pSMSOp.wPlayType, wTableName = OpValue_Table_SMSOpCust.mLookup.ToString() });

                //mAgent
                _list.Add(new Share.Models.OpTableCodeKeyModel() { wKey = pSMSOp.wAgentCodeIn, wTableName = OpValue_Table_SMSOpCust.mAgent.ToString() });
                //mAgent_m2
                _list.Add(new Share.Models.OpTableCodeKeyModel() { wKey = pSMSOp.wIntroducerCodeIn, wTableName = OpValue_Table_SMSOpCust.mAgent_m2.ToString() });
                string _msg = string.Empty;
                string pXMLStr = Transform.ToXML<Share.Models.OpTableCodeKeyModel>(_list).InnerXml;
                XmlElement _pXMLStr = Transform.ToXmlElement(XElement.Parse(pXMLStr));
                List<WS_OP.OP_GetValue_SMSOperateCustStatusResult> _resultList = new List<WS_OP.OP_GetValue_SMSOperateCustStatusResult>();
                WS_OP.OP_GetValue_SMSOperateCustStatusRt _sMSOperateCustStatus = new WS_OP.OP_GetValue_SMSOperateCustStatusRt() {
                    pXML = _pXMLStr
                };
                _resultList = _os.OP_GetValue_SMSOperateCustStatus(_sMSOperateCustStatus, ref _msg).ToList();
                if (_resultList != null) {
                    //mCurrency
                    pSMSOp.wCapitalCurrCodeCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mCurrency.ToString()).Select(s => s.wValue).FirstOrDefault();

                    //mCurrency_m2
                    pSMSOp.wCustCurrCodeCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mCurrency_m2.ToString()).Select(s => s.wValue).FirstOrDefault();

                    //mCurrency_m2
                    pSMSOp.wSettleCurrCodeCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mCurrency_m3.ToString()).Select(s => s.wValue).FirstOrDefault();

                    //mCustomer  R#32100 轉mCustomer table到RollsMary_Operate 20170531
                    //  pSMSOp.wCustCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mCustomer.ToString()).Select(s => s.wValue).FirstOrDefault();


                    //mUsr
                    pSMSOp.wUpdBy = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mUsr.ToString()).Select(s => s.wValue).FirstOrDefault();
                    pSMSOp.wUsrId = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mUsr.ToString()).Select(s => s.wValue2).FirstOrDefault();

                    //mUsr_m2
                    //pSMSOp.wFollowStaff = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mFollow.ToString()).Select(s => s.wValue).FirstOrDefault();

                    //mLookup 用回RollsMary_Operate裡面的mLookUp
                    pSMSOp.wGameSiteName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mLookup.ToString()).Select(s => s.wValue).FirstOrDefault();


                    //mLookup
                    pSMSOp.wType = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mLookup.ToString()).Select(s => s.wValue).FirstOrDefault();

                    //mAgent
                    pSMSOp.wAgentCode_Display = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent.ToString()).Select(s => s.wValue).FirstOrDefault();
                    pSMSOp.wAgentCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent.ToString()).Select(s => s.wValue2).FirstOrDefault();

                    //mAgent_m2
                    pSMSOp.wIntroAgentCode_Display = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent_m2.ToString()).Select(s => s.wValue).FirstOrDefault();
                    pSMSOp.wIntroAgentCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent_m2.ToString()).Select(s => s.wValue2).FirstOrDefault();
                }
            }
        }

        private List<GetSMSOperateShareTelLstResult> GetSMSOperateShareTelLst(string pTemplateType, long pRowID, int pSectionNo, bool pIsUpdateRatio, List<long> pDelCompRIDLst, ref string pMsg, bool pIsSMSResend = false) {
            GetSMSOperateShareTelLstRt _rt = new GetSMSOperateShareTelLstRt() { RowID = pRowID, pSectionNo = pSectionNo };
            var _rtnList = new List<GetSMSOperateShareTelLstResult>();
            WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(operateconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(_rt);
                    GetSMSOperateCustStatusResult _SMSOp = new GetSMSOperateCustStatusResult();
                    if (pIsSMSResend) {
                        _SMSOp = _dc.GetSMSOperateCustStatus_Resend(pTemplateType, _rt.RowID, _rt.pSectionNo, pIsUpdateRatio).Select(s => s.CastWithPropertyNames<GetSMSOperateCustStatusResult>()).FirstOrDefault();
                    }
                    else {
                        _SMSOp = _dc.GetSMSOperateCustStatus(pTemplateType, _rt.RowID, _rt.pSectionNo, pIsUpdateRatio).FirstOrDefault();

                    }
                    if (_SMSOp != null) {
                        List<Share.Models.OpTableCodeKeyModel> _keyList = new List<Share.Models.OpTableCodeKeyModel>();
                        //mAgent
                        _keyList.Add(new Share.Models.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = _SMSOp.wAgentCodeIn });
                        //mAgent
                        _keyList.Add(new Share.Models.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = _SMSOp.wIntroducerCodeIn });
                        //mCustomer R#32100 轉mCustomer table到RollsMary_Operate @2017-5-25
                        // _keyList.Add(new OpTableCodeKeyModel() { wTableName = "mCustomer", wKey = _SMSOp.wCustomerRID.ToString() });

                        string _pXmlStr = Transform.ToXML<Share.Models.OpTableCodeKeyModel>(_keyList).InnerXml;
                        XmlElement _pXml = Transform.ToXmlElement(XElement.Parse(_pXmlStr));
                        WS_OP.OP_GetValue_SMSOperateCustStatusRt _sMSOperateCustStatusRt = new WS_OP.OP_GetValue_SMSOperateCustStatusRt() {
                            pXML = _pXml
                        };
                        var _valueList = _os.OP_GetValue_SMSOperateCustStatus(_sMSOperateCustStatusRt, ref pMsg).ToList();
                        if (_valueList != null && _valueList.Count > 0) {
                            string pOperateAgentCode_Display = _valueList.Where(s => s.wKey == _SMSOp.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValue).FirstOrDefault();
                            string pOperateAgentCName = _valueList.Where(s => s.wKey == _SMSOp.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValue2).FirstOrDefault();
                            string pIntroAgentCode_Display = _valueList.Where(s => s.wKey == _SMSOp.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValue).FirstOrDefault();
                            string pIntroAgentCName = _valueList.Where(s => s.wKey == _SMSOp.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValue2).FirstOrDefault();
                            // string pCustomerCName = _SMSOp.wCustomerCName; // R#32100 轉mCustomer table到RollsMary_Operate @2017-5-25 //_valueList.Where(s => s.wKey == _SMSOp.wCustomerRID.ToString() && s.wTableName == "mCustomer").Select(c => c.wValue).FirstOrDefault();

                            List<GetDelCompRIDLstResult> _delCompRIDLst = new List<GetDelCompRIDLstResult>();
                            XElement _xmlDelCompRIDLst = null;
                            if (pDelCompRIDLst != null && pDelCompRIDLst.Count > 0) {
                                _delCompRIDLst.AddRange(pDelCompRIDLst.Select(s => new GetDelCompRIDLstResult() {
                                    wDelOperateCompRID = s
                                }));
                                string pDelCompRIDLstStr = Transform.ToXML<GetDelCompRIDLstResult>(_delCompRIDLst).InnerXml;
                                _xmlDelCompRIDLst = XElement.Parse(pDelCompRIDLstStr);
                            }

                            _rtnList = _dc.GetSMSOperateShareTelLst(_rt.RowID, _rt.pSectionNo, _xmlDelCompRIDLst).ToList();
                            if (_rtnList != null && _rtnList.Count > 0) {
                                List<Share.Models.OpTableCodeKeyModel> _SMSKeyList = new List<Share.Models.OpTableCodeKeyModel>();
                                //mAgent
                                _SMSKeyList.AddRange(
                                           (from o in _rtnList
                                            group o by o.wAgentCodeIn into g
                                            select new Share.Models.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                            );

                                string _pSMSXmlStr = Transform.ToXML<Share.Models.OpTableCodeKeyModel>(_SMSKeyList).InnerXml;
                                XmlElement _pSMSXml = Transform.ToXmlElement(XElement.Parse(_pSMSXmlStr));
                                WS_OP.OP_GetValue_SMSOperateShareTelRt _sMSOperateShareTelRt = new WS_OP.OP_GetValue_SMSOperateShareTelRt() {
                                    pXML = _pSMSXml
                                };
                                var _SMSValueList = _os.OP_GetValue_SMSOperateShareTel(_sMSOperateShareTelRt, ref pMsg).ToList();
                                if (_SMSValueList != null && _SMSValueList.Count > 0) {
                                    foreach (var o in _rtnList) {
                                        if (o.rowID == 999999) continue;//rowID为99999不用替换
                                        string wWrittenLang = _SMSValueList.Where(s => s.wKey == o.wAgentCodeIn.ToString() && s.wTableName == "mAgent").Select(c => c.wValue).FirstOrDefault();
                                        string wCName = _SMSValueList.Where(s => s.wKey == o.wAgentCodeIn.ToString() && s.wTableName == "mAgent").Select(c => c.wValue2).FirstOrDefault();
                                        string wTelSMS = _SMSValueList.Where(s => s.wKey == o.wAgentCodeIn.ToString() && s.wTableName == "mAgent").Select(c => c.wValue3).FirstOrDefault();
                                        if (o.wType == "I") {
                                            o.wShareCName = wCName;
                                            if (!string.IsNullOrEmpty(wTelSMS)) {
                                                o.wTelSMS = wTelSMS.Substring(0, 1) != "+" ? "+" + wTelSMS : wTelSMS;
                                            }
                                            o.wSMSLanguage = string.IsNullOrEmpty(wWrittenLang) ? "HKG" : wWrittenLang;
                                        }
                                        else {
                                            if (string.IsNullOrEmpty(o.wAgentCodeIn)) {
                                                o.wSMSLanguage = "HKG";
                                            }
                                            else {
                                                o.wSMSLanguage = string.IsNullOrEmpty(wWrittenLang) ? "HKG" : wWrittenLang;
                                            }
                                        }

                                        o.wOperateAgent = o.wOperateAgent.Replace("<wsOperateAgentCode_Display>", pOperateAgentCode_Display);
                                        o.wOperateAgent = o.wOperateAgent.Replace("<wsOperateAgentCName>", pOperateAgentCName);
                                        o.wOperateAgent = o.wOperateAgent.Replace("<wsIntroAgentCode_Display>", pIntroAgentCode_Display);
                                        o.wOperateAgent = o.wOperateAgent.Replace("<wsIntroAgentCName>", pIntroAgentCName);
                                        // o.wCustomerCName = o.wCustomerCName.Replace("<wsCustomerCName>", pCustomerCName);

                                    }
                                }
                            }

                            //}
                        }
                    }
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void SetBeforeProcessSMS_Operate(WS_OP.OP_GetAgent_ByKeyResult agentResult, string smsMsg, List<SMSMessage> lstMsg, RollsMary.Data.RequestModels.SMSOperateDb.SetTransferSMSRt pRt, List<eSMSTelDtl> smsTelDtl, string smsType, string pSendType, bool pPreviewMode, ref string pMsg) {
            string _telStr = "";
            #region Special for AA1
            bool requestNotSend = false;
            //Special for AA1 不收RollingCash & TableRoll SMS, Status 會轉做新加入R = Request Not Send
            if ((pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH || pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                && pRt.pAgentCodeIn != agentResult.wAgentCodeIn && agentResult.wAgentCodeIn == "1000010180") {
                requestNotSend = true;
            }
            #endregion
            if (!pPreviewMode) {
                foreach (eSMSTelDtl _telRecord in smsTelDtl.OrderBy(q => q.wTelNo)) {
                    if (!string.IsNullOrEmpty(_telStr))
                        _telStr += ",";
                    _telStr += _telRecord.wTelNo;
                }
                List<Share.Models.SMS.eSMSExten> _sms = new List<Share.Models.SMS.eSMSExten>();
                List<Share.Models.SMS.eSMSMessage> _smsMsg = new List<Share.Models.SMS.eSMSMessage>();
                Share.Models.SMS.eSMSExten _data = new Share.Models.SMS.eSMSExten() {
                    RowID = 0,
                    wCompNo = pRt.pCompNo,
                    wCageCodeIn = pRt.pCageCodeIn,
                    wLineGrp = agentResult.wLineGrp ?? pRt.pLineGrp, //Share.Global.LoginInfo.wLineGrp
                    wDate = DateTime.UtcNow.AddHours(8),
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wMessage = smsMsg,
                    wSendGrp = (string.IsNullOrEmpty(agentResult.wAgentCodeIn) ? _telStr : agentResult.wAgentCodeIn) + ";",
                    wAgentLevel = agentResult.wAgentLevel == 0 ? 99 : agentResult.wAgentLevel,
                    wRelatedAgentCodeIn = "",
                    wSendDateTime = DateTime.UtcNow.AddHours(8),
                    wShift = pRt.wShift ?? "",
                    wType = smsType,
                    wStatus = (pRt.pNotSendMode ? "C" : (requestNotSend ? "R" : "Q")),
                    wRoomId = null,
                    wIsSentUpLvl = 'N',
                    wBatchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                    //wReferRid = agentResult.RowID,
                    wReferRid = pRt.pRowID,
                    wActionDt = null,
                    wUpdBy = pRt.pUpdBy,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wSendType = pSendType,
                    wSectionNo = pRt.pSectionNo
                };
                _sms.Add(_data);
                foreach (SMSMessage data in lstMsg) {
                    Share.Models.SMS.eSMSMessage _msgData = new Share.Models.SMS.eSMSMessage() {
                        wLang = data.wLang,
                        wRefRowID = 0,
                        wMessage = data.wMessage
                    };
                    _smsMsg.Add(_msgData);
                }


                Share.Models.SMS.SetProcessSMSModel _setRt = new Share.Models.SMS.SetProcessSMSModel() {
                    pDataSMS = _sms,
                    pDataSMSMsg = _smsMsg,
                    pDataSMSTelDtl = smsTelDtl,
                    pMainCompNo = pRt.bMainCompNo,
                    pActionType = pRt.bActionType,
                    pNonceToken = pRt.bNonceToken
                };
                int? pErrCode = null;
                SetProcessSMS_Operate(_setRt, ref pErrCode, ref pMsg);
                if (pErrCode == 0) {
                    pMsg = "OK";
                }
            }
        }

        private void GetSMSLvlTemplateMarry(string SMSTemplateType, int RecipientType, string lang, ref List<SMSStage1Model> lv1List, ref List<SMSStage2Model> lv2List, ref List<SMSStage3Model> lv3List) {
            string _msg = string.Empty;
            WS_OP.OP_GetSMSLvlTemplateRt _rt = new WS_OP.OP_GetSMSLvlTemplateRt() {
                pSMSTemplateType = SMSTemplateType,
                pRecipientType = RecipientType,
                pLang = lang,
                bPageSize = 9999,
                bPageNum = 1
            };
            WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
            lv1List = _os.OP_GetSMSLvl1Template(_rt, ref _msg).Select(s => s.CastWithPropertyNames<SMSStage1Model>()).ToList();
            lv2List = _os.OP_GetSMSLvl2Template(_rt, ref _msg).Select(s => s.CastWithPropertyNames<SMSStage2Model>()).ToList();
            lv3List = _os.OP_GetSMSLvl3Template(_rt, ref _msg).Select(s => s.CastWithPropertyNames<SMSStage3Model>()).ToList();
        }

        private string SetProcessSMS_Operate(Share.Models.SMS.SetProcessSMSModel pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (OperateDbDataContext _OpDbDc = new OperateDbDataContext(operateconnectionString)) {
                    XElement _XMLSMS = null;
                    XElement _XMLSMSMSg = null;
                    XElement _XMLSMSExtandDtl = null;
                    XElement _XMLKeyValue = null;
                    XElement _XMLSMSDtlKeyValue = null;
                    XElement _XMLKey = null;
                    GetSMSAgentAssistanceRt _bdRt = new GetSMSAgentAssistanceRt();
                    foreach (var item in pRt.pDataSMS) {
                        item.wType = (item.wType ?? "").Replace("SMS_OPERATE_RM_", "SMS_OPERATE_");
                    }
                    List<long> _referRidList = pRt.pDataSMS.Where(s => s.wReferRid != null).Select(s => s.wReferRid ?? 0).ToList();
                    List<int> _wCompNoList = new List<int>();

                    List<Share.Models.OpTableCodeKeyModel> _keyList = new List<Share.Models.OpTableCodeKeyModel>();

                    //获取 CompNo
                    _referRidList.ForEach(s => _keyList.Add(new Share.Models.OpTableCodeKeyModel() { wTableName = "eOperateTranComp", wKey = s.ToString() }));
                    string _pXmlStr = Transform.ToXML<Share.Models.OpTableCodeKeyModel>(_keyList).InnerXml;
                    var _CompNoList = _OpDbDc.GetOperateCompNo(XElement.Parse(_pXmlStr)).ToList();

                    //根据CompNo获取LocationGrp ,RoomId,SmsStaffCage                           
                    WS_OP.OperateSoapClient _O = new WS_OP.OperateSoapClient();
                    WS_OP.OP_GetValue_SetProcessSMSRt _rt = new WS_OP.OP_GetValue_SetProcessSMSRt();
                    List<WS_OP.OpTableCodeKeyModel> _m = new List<WS_OP.OpTableCodeKeyModel>();
                    _CompNoList.ForEach(r => _m.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mComLG", wKey = r.wValue.ToString() }));
                    _CompNoList.ForEach(r => _m.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mComRID", wKey = r.wValue.ToString() }));
                    _CompNoList.ForEach(r => _m.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mComSSC", wKey = r.wValue.ToString() }));
                    //pRt.pDataSMS.ForEach(r => _m.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = r.wSendGrp }));
                    _m.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mMuti", wKey = string.Empty });//mMuti表示多個表，它來識別

                    string _pKeyXML = Transform.ToXML<WS_OP.OpTableCodeKeyModel>(_m).InnerXml;
                    string _pXMLSMS = Transform.ToXML<Share.Models.SMS.eSMSExten>(pRt.pDataSMS).InnerXml;
                    string _pXMLSMSExtandDtl = Transform.ToXML<Share.Models.SMS.eSMSTelDtl>(pRt.pDataSMSTelDtl ?? new List<eSMSTelDtl>()).InnerXml;

                    _XMLKey = XElement.Parse(_pKeyXML);
                    _XMLSMS = XElement.Parse(_pXMLSMS);
                    _XMLSMSExtandDtl = XElement.Parse(_pXMLSMSExtandDtl);

                    //_rt.pOpTableKeyList = _m.ToArray();
                    _rt.pXML = Transform.ToXmlElement(_XMLKey);
                    _rt.pSmsXML = Transform.ToXmlElement(_XMLSMS);
                    _rt.pSmsTelDtlXML = Transform.ToXmlElement(_XMLSMSExtandDtl);

                    var _locationGrpList = _O.OP_GetValue_SetProcessSMS(_rt, ref pMsg);
                    var _SMSDtlKeyValueList = _O.OP_GetValue_SetSMSDtl(ref pMsg);
                    foreach (var item in pRt.pDataSMS) {
                        int? _compNo = _CompNoList.Where(r => r.wKey == item.wReferRid).Select(r => r.wValue).FirstOrDefault();
                        if (_compNo != null && _compNo > 0) {
                            item.wCompNo = _compNo;
                        }
                        item.wRoomId = Convert.ToInt32(_locationGrpList.Where(r => r.wTableName == "mComRID" && r.wKey == item.wCompNo.ToString()).Select(r => r.wValue1).FirstOrDefault());
                        //1.傳入sp前將SMS_OPERATE_RM_xxxx改為SMS_OPERATE_xxx，因為會從mUsrSMSGroup取數據(裏面只有SMS_OPERATE_xxx),
                        //2.Data 因為SMS_OPERATE_xxx舊版有用到，為了舊版可以正常運行，所以RollsMary data[mSMSLexL1, mSMSLexL2,mSMSLexL3]改為SMS_OPERATE_RM_xxxx
                        item.wLocationGrp = _locationGrpList.Where(r => r.wTableName == "mComLG" && r.wKey == item.wCompNo.ToString()).Select(r => r.wValue).FirstOrDefault();
                        item.wSmsStaffCage = _locationGrpList.Where(r => r.wTableName == "mComSSC" && r.wKey == item.wCompNo.ToString()).Select(r => r.wValue).FirstOrDefault();
                        item.wDefaultMainCompNo = Convert.ToInt32(_locationGrpList.Where(r => r.wTableName == "mComLG" && r.wKey == item.wCompNo.ToString()).Select(r => r.wValue1).FirstOrDefault());
                        item.wCompShiftDate = Convert.ToDateTime(_locationGrpList.Where(r => r.wTableName == "mComLG" && r.wKey == item.wCompNo.ToString()).Select(r => r.wValue2).FirstOrDefault());
                    }

                    string _pXMLSMSMsg = Transform.ToXML<Share.Models.SMS.eSMSMessage>(pRt.pDataSMSMsg).InnerXml;
                    string _pXMLKeyValue = Transform.ToXML<WS_OP.OP_GetValue_SetProcessSMSResult>(_locationGrpList.Where(r => r.wTableName == "mAgent" || r.wTableName == "mCountry" || r.wTableName == "AgentCodeIn_UOStatus" || r.wTableName == "SendType_UOStatus" || r.wTableName == "eUsrSMSTel" || r.wTableName == "mUsr" || r.wTableName == "mSysTable").ToList()).InnerXml;
                    string _pSMSDtlKeyValue = Transform.ToXML<WS_OP.OP_GetValue_SetSMSDtlResult>(_SMSDtlKeyValueList.ToList()).InnerXml;
                    _XMLSMSMSg = XElement.Parse(_pXMLSMSMsg);
                    _XMLKeyValue = XElement.Parse(_pXMLKeyValue);
                    _XMLSMSDtlKeyValue = XElement.Parse(_pSMSDtlKeyValue);
                    _OpDbDc.SetProcessSMS(_XMLSMS, _XMLSMSMSg, _XMLSMSExtandDtl, _XMLKeyValue, _XMLSMSDtlKeyValue, pRt.pActionType, pRt.pMainCompNo, pRt.pNonceToken, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessSMS", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }




        public List<SetProcessPokerShiftResult> SetProcessPokerShiftInfo(DateTime pDate, int pCompNo, string CageCodeIn, ref int? pErrCode, ref string pMsg) {
            List<SetProcessPokerShiftResult> _rtn = null;
            try {
                using (SUNERPDataContext _dc = new SUNERPDataContext(SUNERPConnectionString)) {
                    _rtn = _dc.SetProcessPokerShift(pDate, CageCodeIn, pCompNo, 0, "", ref pErrCode, ref pMsg).ToList();

                }
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessPokerShift", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }



        public List<SetProcessAgentPreferenceDtlResult> SetProcessAgentPreferenceDtl(string AgentCodeIn, string ProcessCode, ref int? pErrCode, ref string pMsg) {
            List<SetProcessAgentPreferenceDtlResult> _rtn = null;
            try {
                using (SUNERPDataContext _dc = new SUNERPDataContext(SUNERPConnectionString)) {
                    _rtn = _dc.SetProcessAgentPreferenceDtl(AgentCodeIn, ProcessCode, ref pErrCode, ref pMsg).ToList();

                }
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentPreferenceDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public void SetProcessSyncPokerGame(GetPokerTran_ByRowIDResult result) {
            PokerSyncEventIDModel _rtn = new PokerSyncEventIDModel();

            int? pErrCode = 0;
            string pErrMsg = "";

            string _errorMsg = string.Empty;
            string __res = string.Empty;
            try {

                ApiPokerMapping __mapping = new ApiPokerMapping();
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    string _AdminSiteAPIEndPoint = _dc.GetSysTable_ByItemCode("POKERADMINSITE_API_URL").Select(s => s.wValue).FirstOrDefault();
                    if (!string.IsNullOrEmpty(_AdminSiteAPIEndPoint)) {
                        PokerSyncEventIDRt _rt = new PokerSyncEventIDRt();
                        _rt.PokerTranRID = result.PokerTranRID.ToString();
                        _rt.PokaiAppRID = result.PokaiAppRID == result.PokerTranRID.ToString() ? "" : result.PokaiAppRID;
                        _rt.CompetitionRID = result.CompetitionRID;
                        _rt.timezone = 8;
                        _rt.CurrCode = result.CurrCode;
                        _rt.PokerDate = result.PokerDate;
                        //  _rt.PokerDate = DateTime.ParseExact(result.PokerDate.ToString(), "yyyy-MM-dd'T'HH:mm:ss.FFF'Z'", CultureInfo.InvariantCulture);
                        _rt.MinPlayer = result.MinPlayer;
                        _rt.MaxPlayer = result.MaxPlayer;
                        _rt.StartDT = result.StartDT.ToString("HH:mm:ss");
                        _rt.CageCodeIn = result.CageCodeIn;
                        _rt.TableRID = result.TableRID;
                        _rt.Location = result.Location;
                        _rt.state = Convert.ToString(__mapping.ReturnToPokerOption("RecStage", result.RecStage, "PokerTran"));
                        _rt.Posted = "O";
                        _rt.finished = Convert.ToString(__mapping.ReturnToPokerOption("RecStage2", result.RecStage, "PokerTran"));

                        var setting = new JsonSerializerSettings();
                        setting.DateTimeZoneHandling = DateTimeZoneHandling.Utc;

                        string json = JsonConvert.SerializeObject(_rt, setting);
                        // CreateFormattedPostRequest(ApiUtil.GetPostDataDictionary(JsonConvert.SerializeObject(_rt), "i"));

                        _AdminSiteAPIEndPoint = _AdminSiteAPIEndPoint + "/api/event/sync";
                        //   _AdminSiteAPIEndPoint = "http://pkserv.qwe123.ga/api/event/sync";


                        try {
                            ApiProcess apiProcess = new ApiProcess();
                            __res = apiProcess.PostDataToRESTSimple(_AdminSiteAPIEndPoint, json);
                            _rtn = JsonConvert.DeserializeObject<PokerSyncEventIDModel>(__res);
                            //rrorMsg = _AdminSiteAPIEndPoint;

                        }
                        catch (Exception _apiEx) {

                            _errorMsg = "Call Api Sync Poker Game Failed:" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                        }
                        if (!string.IsNullOrEmpty(_errorMsg)) {
                            throw new Exception(_errorMsg);
                        }




                        //  _rtn =

                        //apiProcess.PostDataToRESTSimple(, json + (string.IsNullOrEmpty(json) ? "" : "&fromRollexSVC=1&" + "actionDatetime=" + DateTime.Now.ToString(ConstantString.STR_DATETIME)));


                        //    ApiProcess.PostDataToRESTSimple(_AdminSiteAPIEndPoint, json, false, "", null, QueueType.SUN_POKER);

                        /*   try {

                               _rtn = Utils.CallApi<PokerSyncEventIDModel>(_AdminSiteAPIEndPoint, "/api/event/sync", _rt, 5000, Utils.CallApiMethod.POST);


                           } catch (Exception _apiEx) {
                               _errorMsg = "Call Api Sync Poker Game Failed:" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                           }
                           if (!string.IsNullOrEmpty(_errorMsg)) {
                               throw new Exception(_errorMsg);
                           }
                           */
                    }
                }


                using (SUNERPDataContext _sunerpdc = new SUNERPDataContext(SUNERPConnectionString)) {
                    //result.PokaiAppRID = _rtn.PokaiAppRID;

                    XElement pPokerXML = null;
                    List<Data.RequestModels.Poker.setPokerTranItem> Item = new List<Data.RequestModels.Poker.setPokerTranItem>();
                    Item.Add(new Data.RequestModels.Poker.setPokerTranItem {
                        RowID = result.PokerTranRID,
                        PokaiAppRID = (string.IsNullOrEmpty(_rtn.PokaiAppRID)) ? result.PokaiAppRID : _rtn.PokaiAppRID,
                        RefNo = result.RefNo,
                        GameType = result.GameType,
                        CompetitionRID = result.CompetitionRID,
                        CageCodeIn = result.CageCodeIn,
                        TableRID = result.TableRID,
                        CurrCode = result.CurrCode,
                        PokerDate = result.PokerDate,
                        StartDT = result.StartDT,
                        EndDT = result.EndDT,
                        BigBlind = result.BigBlind,
                        SmallBlind = result.SmallBlind,
                        MinCapital = result.MinCapital,
                        CompNo = result.CompNo,
                        EntryFee = result.EntryFee,
                        RecStatus = result.RecStage == "FINISHED" ? 'T' : 'A',
                        RecStage = result.RecStage,
                        MinPlayer = result.MinPlayer,
                        MaxPlayer = result.MaxPlayer,
                        PrivacyJoin = result.PrivacyJoin,
                        PrivacyView = result.PrivacyView,
                        CrtTimestamp = result.CrtTimestamp,
                        UpdDT = result.UpdDT,
                        UpdBy = 1000000000,
                        Remark = result.Remark,
                        RecordState = 'U'
                    });

                    string _pPokerXMLStr = Transform.ToXML<Data.RequestModels.Poker.setPokerTranItem>(Item).InnerXml;
                    pPokerXML = XElement.Parse(_pPokerXMLStr);

                    _sunerpdc.SetPokerTran(pPokerXML, result.CompNo, 0, "", ref pErrCode, ref pErrMsg);

                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Data.AcsUtils.WriteEvtLog("SetProcessSyncPokerGame", _ex);
                throw new Exception(_ex.Message);
            }
        }




        public GetPokerTran_ByRowIDResult GetPokerTran_ByRowIDInfo(long RowID) {
            GetPokerTran_ByRowIDResult _rtn = null;
            try {
                using (SUNERPDataContext _dc = new SUNERPDataContext(SUNERPConnectionString)) {
                    _rtn = _dc.GetPokerTran_ByRowID("", RowID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetPokerTran_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetFundInBPlayInfoResult GetFundInBPlayInfo(long? pReferRID) {
            GetFundInBPlayInfoResult _rtn = null;
            try {
                using (SUNERPDataContext _dc = new SUNERPDataContext(SUNERPConnectionString)) {
                    _rtn = _dc.GetFundInBPlayInfo(pReferRID).FirstOrDefault();
                }
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetFundInBPlayInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public void SetSMSQueProcsIOUForOverOutstandingHalf(string pGuid, bool? pIsSpecial, ref int? pErrCode, ref string ErrMsg) {
            try {

                try {
                    using (SUNERPDataContext dc = new SUNERPDataContext(SUNERPConnectionString)) {
                        dc.SetSMSQueProcsIOUForOverOutstandingHalf(pGuid, pIsSpecial, ref pErrCode, ref ErrMsg);
                    }
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex); ;
                    throw new Exception(_ex.Message);
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void CheckIfNeedCheckInRemindComp(string pAgentCodeIn, string pRollTranNo, ref int? pErrCode, ref string pErrMsg) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {

                    string _endPoint = _dc.GetSysTable_ByItemCode("BENEFITTOLIST_URL").Select(s => s.wValue).FirstOrDefault();
                    BenefitToListRt _rt = new BenefitToListRt();
                    _rt.agent_code_in = pAgentCodeIn;

                    List<BenefitToList_Data> _rtnResult = null;
                    string _hasBenefit = "N";
                    try {
                        _rtnResult = Utils.CallApi<List<BenefitToList_Data>>(_endPoint, "/benefits/withAgentCodeIn", _rt, 5000, Utils.CallApiMethod.POST);
                        if (_rtnResult != null && _rtnResult.Where(s => s.count_unused > 0 || s.count_unused == -1).Any()) {
                            _hasBenefit = "Y";
                        }
                    }
                    catch (Exception _apiEx) {
                        pErrCode = 999;
                        pErrMsg = "Call Api withAgentCodeIn Failed：" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                    }

                    if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                        using (SUNERPDataContext _sunerpdc = new SUNERPDataContext(SUNERPConnectionString)) {
                            _sunerpdc.SetSMSQueue_CheckInRemindComp(pRollTranNo, _hasBenefit, ref pErrCode, ref pErrMsg);
                        }
                    }
                }
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog("CheckIfNeedCheckInRemindComp", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public void SetSMSQueProcsPitTran10MLoss(long? pRowID, string pUUID, ref int? pErrCode, ref string ErrMsg) {
            try {

                try {
                    using (SUNERPDataContext dc = new SUNERPDataContext(SUNERPConnectionString)) {
                        dc.CommandTimeout = 300;
                        dc.SetSMSQueProcsPitTran10MLoss(pRowID, pUUID, ref pErrCode, ref ErrMsg);
                    }
                }
                catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex); ;
                    throw new Exception(_ex.Message);
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetOperateCustWinDoubleSMS(string pRefNo, ref int? pErrCode, ref string pErrMsg) {
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(operateconnectionString)) {
                    List<GetSMSOperateCustWinDoubleResult> _rtnList = _dc.GetSMSOperateCustWinDouble(pRefNo).ToList();
                    if (_rtnList != null && _rtnList.Count > 0) {
                        List<Data.WS_OP.OpTableCodeKeyModel> _keyList = new List<Data.WS_OP.OpTableCodeKeyModel>();

                        //mAgent
                        if (_rtnList.Where(s => !string.IsNullOrEmpty(s.wAgentCodeIn)).Any()) {
                            _rtnList.Where(s => !string.IsNullOrEmpty(s.wAgentCodeIn)).Select(p => p.wAgentCodeIn).Distinct().ToList().ForEach(k => _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() {
                                wTableName = "mAgent",
                                wKey = k
                            }));
                        }

                        if (_rtnList.Where(s => !string.IsNullOrEmpty(s.wIntroducer)).Any()) {
                            _rtnList.Where(s => !string.IsNullOrEmpty(s.wIntroducer)).Select(p => p.wIntroducer).Distinct().ToList().ForEach(k => _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() {
                                wTableName = "mAgent",
                                wKey = k
                            }));
                        }

                        //mCurrencyPeriod
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrencyPeriod", wKey = "" });

                        //mSysTable
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mSysTable", wKey = "SMS_SUNPEOPLE_OPSMAN_URL" });
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mSysTable", wKey = "SMS_SUNPEOPLE_OPSMAN_TOKEN" });
                        _keyList.Add(new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mSysTable", wKey = "OPERATE_CUST_WIN_DOUBLE_SMS_GROUPID" });


                        Data.WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new Data.WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();

                        Data.WS_OP.OperateSoapClient _os = new Data.WS_OP.OperateSoapClient();
                        List<Data.WS_OP.OP_GetValue_GetSMSOperateCustWinDoubleResult> _valueList = _os.OP_GetValue_GetSMSOperateCustWinDouble(_valueRt, ref pErrMsg).ToList();
                        if (pErrMsg == "OK") {
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML<Data.WS_OP.OP_GetValue_GetSMSOperateCustWinDoubleResult>(_valueList).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _dc.SetProcessOperateCustWinDoubleSMS(pRefNo, pXML, ref pErrCode, ref pErrMsg);
                        }
                    }
                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Data.AcsUtils.WriteEvtLog("SetProcessOperateCustWinDoubleSMS", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAccountInfoApplicationByRowIDResult GetAccountInfoApplicationByRowID(long pAccountInfoApplicationRid) {
            GetAccountInfoApplicationByRowIDResult _rtn = null;
            try {
                using (SUNERPDataContext _dc = new SUNERPDataContext(SUNERPConnectionString)) {
                    _rtn = _dc.GetAccountInfoApplicationByRowID(pAccountInfoApplicationRid).FirstOrDefault();

                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetRebateApplicationByRowIDResult GetRebateApplicationByRowID(long pRebateApplicationRid) {
            GetRebateApplicationByRowIDResult _rtn = null;
            try {
                using (SUNERPDataContext _dc = new SUNERPDataContext(SUNERPConnectionString)) {
                    _rtn = _dc.GetRebateApplicationByRowID(pRebateApplicationRid).FirstOrDefault();

                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public void SUN_SetAgentApplication(long? pAgARowID, string pAgARecType, string pAgASubRecType, long? pAgAExecutedBy, string pAgAAgentCodeIn, Char pAgARecStatus, string pAgAAppliedReason, string pAgAExaminedReason, string pAgADeptRemark, Char pActionType,
                    bool pIsExamined, int pMainCompNo, string pIndividualJson, string pDtlJson, bool pNeedReturnResult, int pTestMode, ref int? pErrCode, ref string pErrMsg) {
            //int? pErrCode;
            //string ErrMsg = "";

            try {
                using (SUNERPDataContext dc = new SUNERPDataContext(SUNERPConnectionString)) {
                    dc.CommandTimeout = 300;
                    dc.SUN_SetAgentApplication(pAgARowID, pAgARecType, pAgASubRecType, pAgAExecutedBy, pAgAAgentCodeIn, pAgARecStatus, pAgAAppliedReason, pAgAExaminedReason, pAgADeptRemark, pActionType, pIsExamined, pMainCompNo, pIndividualJson, pDtlJson, pNeedReturnResult, pTestMode, ref pErrCode, ref pErrMsg);
                }

            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessHoldChipInt(long pAgentAppRowID, long pExaminedBy, string pAgentCodeIn, string pJsonData, ref int? pErrCode, ref string pErrMsg) {
            try {
                using (SUNERPDataContext _dc = new SUNERPDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 300;
                    _dc.ProcessHoldChipInt(pAgentAppRowID, pExaminedBy, pAgentCodeIn, pJsonData, ref pErrCode, ref pErrMsg);

                }
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsr_QueueResult> GetUsr_Queue(string pStatus) {
            List<GetUsr_QueueResult> _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetUsr_Queue(pStatus).ToList();
                }
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetFundInBPlayInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public void SetUsr(List<GetUsr_QueueResult> pUsrLst, ref int? pErrCode, ref string pErrMsg) {
            long? _rtnRowId = -1;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetUsr_QueueResult>(pUsrLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetUsr(pXML, 'U', 95, "", ref pErrCode, ref pErrMsg, ref _rtnRowId);
                }
                pErrMsg = string.IsNullOrEmpty(pErrMsg) ? "OK" : pErrMsg;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex); ;
                throw new Exception(_ex.Message);
            }
        }

        public void SetUsrDisableMail(List<GetUsr_QueueResult> pUsrLst, ref int? pErrCode, ref string pErrMsg) {
            long? _rtnRowId = -1;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetUsr_QueueResult>(pUsrLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetUsrDisableMail(pXML, "", ref pErrCode, ref pErrMsg);
                }
                pErrMsg = string.IsNullOrEmpty(pErrMsg) ? "OK" : pErrMsg;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex); ;
                throw new Exception(_ex.Message);
            }
        }

        public List<GetLimoUser_QueueResult> GetLimoUser_Queue(string pStatus) {
            List<GetLimoUser_QueueResult> _rtn = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetLimoUser_Queue(pStatus).ToList();
                }
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetFundInBPlayInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public void UpdateLimoUsr(List<GetLimoUser_QueueResult> pUsrLst, ref int? pErrCode, ref string pErrMsg) {
            long? _rtnRowId = -1;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetLimoUser_QueueResult>(pUsrLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.UpdateLimoUsr(pXML, 'U', 95, "", ref pErrCode, ref pErrMsg, ref _rtnRowId);
                }
                pErrMsg = string.IsNullOrEmpty(pErrMsg) ? "OK" : pErrMsg;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex); ;
                throw new Exception(_ex.Message);
            }
        }

        public void SetAgentAppFCMToken(List<SetAgentAppFCMTokenModel> pTokenLst, ref int? pErrCode, ref string pErrMsg) {
            try {

                string basejson = JsonConvert.SerializeObject(new Model.BaseJsonModel());
                string json = JsonConvert.SerializeObject(pTokenLst);

                using (SUNERPDataContext _dc = new SUNERPDataContext(SUNERPConnectionString)) {
                    _dc.SetAgentAppFCMToken(basejson, json, 99, 'N', ref pErrCode, ref pErrMsg);
                }
                pErrMsg = string.IsNullOrEmpty(pErrMsg) ? "OK" : pErrMsg;
            }
            catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex); ;
                throw new Exception(_ex.Message);
            }
        }
    }
}
