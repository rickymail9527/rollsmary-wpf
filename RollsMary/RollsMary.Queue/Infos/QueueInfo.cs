using AcsFabric.Data.Helper;
using Microsoft.International.Converters.TraditionalChineseToSimplifiedConverter;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models.SMS;
using SMSEngine;
using SMSEngine.Models;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Queue.Infos {

    public class QueueInfo {
        private string connectionString = string.Empty;
        private string syncConnectionString = string.Empty;
        private string crmConnectionString = string.Empty;

        public QueueInfo() {
            try {
                connectionString = QueueUtil.RollsMaryConnectionString;
                syncConnectionString = QueueUtil.RollsMarySyncConnectionString;
                crmConnectionString = QueueUtil.CRMConnectionString;
                if (string.IsNullOrEmpty(connectionString)) {
                    connectionString = RollsMary.Queue.Properties.Settings.Default.RollsMaryConnectionString;
                }
                if (string.IsNullOrEmpty(syncConnectionString)) {
                    syncConnectionString = RollsMary.Queue.Properties.Settings.Default.RollsMary_SyncConnectionString;
                }
                if (string.IsNullOrEmpty(crmConnectionString)) {
                    crmConnectionString = RollsMary.Queue.Properties.Settings.Default.CRMConnectionString;
                }
            } catch {
            }
        }

        public List<GetApiLogQueueResult> GetApiLogQueue(string pInclusive, string pExclusive, DateTime? pPrevDateTime, ref DateTime? pCurrDateTime) {
            List<GetApiLogQueueResult> _rtnList = new List<GetApiLogQueueResult>();

            try {
                using (QueueDataContext _dc = new QueueDataContext(syncConnectionString)) {
                    _rtnList = _dc.GetApiLogQueue(pInclusive, pExclusive, pPrevDateTime, ref pCurrDateTime).ToList();
                }
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex); ;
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (System.Exception _ex) {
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
            } catch (System.Exception _ex) {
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
            } catch (System.Exception _ex) {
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
            } catch (System.Exception _ex) {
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
            } catch (System.Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (System.Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception) {// can not wirte data to database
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
                        string newCapitalStr = "";
                        string newLeaveStr = "";
                        List<string> ManageSMSTypeList = new List<string>();
                        string _custWrittenLang = "zh-TW";
                        string _telStr = "";
                        string _commStr = "";

                        List<GetSMSAgentFollowResult> _SMSAgentFollow = new List<GetSMSAgentFollowResult>();
                        List<GetSMSAgentFollowResult> AgentFollowLst = new List<GetSMSAgentFollowResult>();
                        List<string> TeamFollowLst = new List<string>();
                        string[] _smsTypeToFollowStaff = { SMSTemplateType.SMS_IOUWARN,SMSTemplateType.SMS_EASYBET_AGENTDAILY,SMSTemplateType.SMS_IOUWARN_ONEDAYTOOVERDUE
                                                };
                        string[] _smsTypeToFollowTeam = { SMSTemplateType.SMS_CUSTWINLOSS_EXIT, SMSTemplateType.SMS_CUSTWINLOSS_OPEN
                                                };
                        string[] _MDStaffFollowSMSLst = { SMSTemplateType.SMS_EASYBET_AGENTDAILY };

                        string[] _MDStaffFollowSMSLst_MainInCharge = { SMSTemplateType.SMS_IOUWARN };

                        switch (pRt.pSMSType) {
                            case SMSTemplateType.SMS_STORE:
                            case SMSTemplateType.SMS_MONTHLYINT:
                            case SMSTemplateType.SMS_CHIPI:

                                #region SMS_STORE

                                //if (pRt.pSMSType SMSTemplateType.SMS_STORE== SMSTemplateType.SMS_STORE.ToString()) {
                                //_ChipTranStore = _dc.GetSMSChip(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                decimal _ttlAmt = 0;
                                if (pRt.pRowIDList != null) {
                                    foreach (long RowID in pRt.pRowIDList) {
                                        _ChipTranStore = _dc.GetSMSChip(RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                        _ttlAmt += _ChipTranStore.wTtlCashChip;
                                    }
                                } else {
                                    _ChipTranStore = _dc.GetSMSChip(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                    _ttlAmt += _ChipTranStore.wTtlCashChip;
                                }
                                _ChipTranStore.wTtlCashChip = _ttlAmt;
                                if (_ChipTranStore.wType == 'B') {
                                    _smsEbolaTemplateType = TemplateType.SMS_STORE;
                                    _smsTemplateType = SMSTemplateType.SMS_STORE;
                                } else {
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
                                } else {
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
                                    if (pRt.pData == null) {//發給Agent
                                        _AccountTypeUpDownV2Model = _dc.GetSMSAccountTypeUpV2(pRt.pRowID, 0).Select(s => s.CastWithPropertyNames<SMSAccountTypeUpDownV2Model>()).FirstOrDefault();
                                        _smsEbolaTemplateType = TemplateType.SMS_ACCOUNTTYPEUP_V2;
                                        _smsTemplateType = SMSTemplateType.SMS_ACCOUNTTYPEUP_V2;
                                        _smsRecipientType = RecipientType.AGENT;
                                    } else {//發給跟進人
                                        GetSMSAgentFollowResult _agentFollowResult = pRt.pData.CastWithPropertyNames<GetSMSAgentFollowResult>();
                                        _SMSAgentFollow.Add(_agentFollowResult);
                                        _AccountTypeUpDownV2Model = _dc.GetSMSAccountTypeUpV2(pRt.pRowID, _agentFollowResult.wUsrRid).Select(s => s.CastWithPropertyNames<SMSAccountTypeUpDownV2Model>()).FirstOrDefault();
                                        _smsEbolaTemplateType = TemplateType.SMS_ACCOUNTTYPEUP_V2;
                                        _smsTemplateType = SMSTemplateType.SMS_ACCOUNTTYPEUP_V2;
                                        _smsRecipientType = RecipientType.MANAGEMENT;
                                    }
                                } else if (pRt.pResult == "ACCOUNTTYPE_NEARLYDOWNV2SMS") {//戶口即將降級
                                    _AccountTypeUpDownV2Model = _dc.GetSMSAccountTypeNearlyDownV2(pRt.pRowID).Select(s => s.CastWithPropertyNames<SMSAccountTypeUpDownV2Model>()).FirstOrDefault();
                                    _smsEbolaTemplateType = TemplateType.SMS_ACCOUNTTYPENEARLYDOWN_V2;
                                    _smsTemplateType = SMSTemplateType.SMS_ACCOUNTTYPENEARLYDOWN_V2;
                                    _smsRecipientType = RecipientType.AGENT;
                                }

                                pRt.pActionDt = _AccountTypeUpDownV2Model.wActionDt;//需要定時發送
                                _agent = _dc.GetAgent_ByKey(_AccountTypeUpDownV2Model.wAgentCodeIn).FirstOrDefault();
                                if (_smsRecipientType == RecipientType.AGENT) {
                                    _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    _AccountTypeUpDownV2Model.wWrittenLang = _lang;
                                } else {//目前的跟進人都是只用zh-TW
                                    _lang = "zh-TW";
                                    _AccountTypeUpDownV2Model.wWrittenLang = "zh-TW";
                                }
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
                            case SMSTemplateType.SMS_BIRTHDAY_REMIND_BOSS:
                            case SMSTemplateType.SMS_BIRTHDAY_REMIND_MANAGE:
                            case SMSTemplateType.SMS_BIRTHDAY_REMIND_CLIENT:
                                _SMSBirthDayRemind = _dc.GetSMSBirthDayRemind(pRt.pAgentCodeIn, pRt.pDate, pRt.pTranType).Select(S => S.CastWithPropertyNames<Share.Models.SMS.SMSBirthDayRemindModel>()).FirstOrDefault();
                                if (pRt.pTranType == "BIRTHDAY_REMIND_BOSSSMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_BIRTHDAY_REMIND_BOSS;
                                    _smsTemplateType = SMSTemplateType.SMS_BIRTHDAY_REMIND_BOSS;
                                    _smsType = SMSTemplateType.SMS_BIRTHDAY_REMIND_BOSS.ToString();
                                    _smsRecipientType = RecipientType.MANAGEMENT;
                                } else if (pRt.pTranType == "BIRTHDAY_REMIND_MANAGESMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_BIRTHDAY_REMIND_MANAGE;
                                    _smsTemplateType = SMSTemplateType.SMS_BIRTHDAY_REMIND_MANAGE;
                                    _smsType = SMSTemplateType.SMS_BIRTHDAY_REMIND_MANAGE.ToString();
                                    _smsRecipientType = RecipientType.MANAGEMENT;

                                } else if (pRt.pTranType == "BIRTHDAY_REMIND_CLIENTSMS") {
                                    _smsEbolaTemplateType = TemplateType.SMS_BIRTHDAY_REMIND_MANAGE;
                                    _smsTemplateType = SMSTemplateType.SMS_BIRTHDAY_REMIND_MANAGE;
                                    _smsType = SMSTemplateType.SMS_BIRTHDAY_REMIND_MANAGE.ToString();
                                    _smsRecipientType = RecipientType.AGENT;
                                }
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
                        if (CompEnquiryTelLst.Count > 0) {
                            foreach (GetCompEnquiryTelResult enquiryTel in CompEnquiryTelLst) {
                                _globalModel.wEnquiryTel += (string.IsNullOrEmpty(_globalModel.wEnquiryTel) ? "" : ",") + enquiryTel.wTel;
                            }
                        } else
                            _globalModel.wEnquiryTel = "";

                        #endregion Global

                        switch (pRt.pSMSType) {
                            case SMSTemplateType.SMS_STORE:
                            case SMSTemplateType.SMS_MONTHLYINT:
                            case SMSTemplateType.SMS_CHIPI:
                            case SMSTemplateType.SMS_EASYBET_AGENTDAILY:
                            case SMSTemplateType.SMS_AGENT_FOLLOW_UPD:
                            case SMSTemplateType.SMS_BIRTHDAY_REMIND_BOSS:
                            case SMSTemplateType.SMS_BIRTHDAY_REMIND_MANAGE:
                            case SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN:
                                ManageSMSTypeList.Add(_smsType);
                                break;
                        }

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
                            if (_agent.wWrittenLang == "CHN") {
                                _CHN_Msg = ChineseConverter.Convert(_rtnStrList[0], ChineseConversionDirection.TraditionalToSimplified);
                                _smsMessage.Add(new SMSMessage { wLang = _agent.wWrittenLang, wMessage = _CHN_Msg });
                            } else {
                                _smsMessage.Add(new SMSMessage { wLang = _agent.wWrittenLang, wMessage = _rtnStrList[0] });
                            }

                            //如果戶口人語言不是中文, 沒有中文語言MSG, 要GEN 中文 系統顯示用, SET _rtnStrList[0] 為中文
                            if (_lang != "zh-TW" || _zhTW_Msg == "") {
                                if (pRt.pSMSType == SMSTemplateType.SMS_EXPDAILY_COMPLEX) {
                                    (_smsDataObj as Model.DailyExpModel).wWrittenLang = "HKG";
                                }

                                GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                _se.SetRules(_l1List, _l2List, _l3List);
                                _ReturnSMSEbola = new SMSEbola() {
                                    Lang = "zh-TW",//pRt.bLang,
                                    TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                    RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                };
                                //if(_smsDataObj.GetType())
                                _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);

                                _ReturnSMSEbola = _se.SMSEngineProcess(
                                _ReturnSMSEbola
                                , null);
                                _rtnStrList = new List<string>();
                                _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                _zhTW_Msg = _rtnStrList[0];
                            }
                            _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                            _UsrSMSTelList = _dc.GetUsrSMSTel(_agent.wAgentCodeIn, 0, __SMSUserType.Agent, "", _smsType).ToList();
                            if (pRt.pSMSType == SMSTemplateType.SMS_IOUWARN && !string.IsNullOrEmpty(pRt.pTelNo)) {
                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pTelNo });
                            } else {
                                foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _telRecord.wTel });
                                }
                            }
                            //發送給AGNET 及 CUSTOMER
                            //2018-04-10 戶口升級比較特殊，當發給跟進人的時候，GetUsrSMSTel會Get到Agent的信息，再發一次，所以特殊處理
                            if (pRt.pSMSType != SMSTemplateType.SMS_AGENTTRAN && pRt.pSMSType != SMSTemplateType.SMS_IOUWARN_ONEDAYTOOVERDUE &&
                                pRt.pSMSType != SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN &&
                                (pRt.pSMSType != SMSTemplateType.SMS_ACCOUNTTYPE || _smsRecipientType == RecipientType.AGENT)) {
                                SetBeforeProcessSMS(_agent, _zhTW_Msg, _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Agent, pRt.pPreviewMode, ref pMsg);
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
                            //發送管理層, 只有中文, 不分語言 _rtnStrList[0] 已是中文

                            #region 管理層 SMS

                            foreach (string _manageSMSType in ManageSMSTypeList) {

                                #region 管理層 Template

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

                            #region MD Follow SMS OP#11497
                            if (_smsTypeToFollowStaff.Contains(pRt.pSMSType.ToString()) || _smsTypeToFollowTeam.Contains(pRt.pSMSType.ToString()) || pRt.pSMSType.ToString() == SMSTemplateType.SMS_AGENT_FOLLOW_UPD ||
                                (pRt.pSMSType.ToString() == SMSTemplateType.SMS_ACCOUNTTYPE && _smsRecipientType == RecipientType.MANAGEMENT)) {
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
                                } else {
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

                                if (_smsTypeToFollowStaff.Contains(pRt.pSMSType.ToString()) || (pRt.pSMSType.ToString() == SMSTemplateType.SMS_ACCOUNTTYPE && _smsRecipientType == RecipientType.MANAGEMENT)) {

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
                    }
                    return _rtnSMSList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                Data.AcsUtils.WriteEvtLog("", _ex);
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
                foreach (eSMSTelDtl _telRecord in smsTelDtl) {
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
                    } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex); ;
                            throw new Exception(_ex.Message);
                        }
                    }

                    //}
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Data.AcsUtils.WriteEvtLog("DailyExpRollingSMS_Error", _ex);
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
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex); ;
                            throw new Exception(_ex.Message);
                        }
                    }
                }
            } catch (Exception _ex) {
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
                _tmpList = pRemainLst.Where(s => s.wLocationGrp == "aust01").ToList();

                if (_tmpList.Count > 0) {
                    _rtn += (_rtn == string.Empty ? "" : "\r\n") + "\r\n<wtxtAusPointBal>:";

                    foreach (GetDailyExpSMSPointBalResult _BalData in _tmpList) {
                        _ExpirePeriod = Func.GetDayFormatByPeriod(_BalData.wExpirePeriod);
                        _ExpirePeriod = _ExpirePeriod == "" ? " (<wtxtUnlimited>)" : "<wtxtTo>" + _ExpirePeriod;

                        _rtn += "\r\n<wtxt" + _BalData.wCurrCode + "><wtxtPointExpireDate>: " + _BalData.wAmount.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>" + _ExpirePeriod;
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                            throw new Exception(_ex.Message);
                        }
                    }
                }
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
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
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSAgentFollow_AccountTypeUpV2Result> GetSMSAgentFollow_AccountTypeUpV2(long? pAgentAccountTypeTranV2Rid) {
            List<GetSMSAgentFollow_AccountTypeUpV2Result> _rtnList = new List<GetSMSAgentFollow_AccountTypeUpV2Result>();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetSMSAgentFollow_AccountTypeUpV2(pAgentAccountTypeTranV2Rid).ToList();
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetSMSAccountStructureResult GetSMSAccountStructure(string pAgentCodeIn) {
            GetSMSAccountStructureResult _rtn = new GetSMSAccountStructureResult();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetSMSAccountStructure(pAgentCodeIn).FirstOrDefault();
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetSMSMDAgentFollowMovementDtlResult GetSMSMDAgentFollowMovementDtl(long RowID) {
            GetSMSMDAgentFollowMovementDtlResult _rtn = new GetSMSMDAgentFollowMovementDtlResult();

            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtn = _dc.GetSMSMDAgentFollowMovementDtl(RowID).FirstOrDefault();
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
    }
}
