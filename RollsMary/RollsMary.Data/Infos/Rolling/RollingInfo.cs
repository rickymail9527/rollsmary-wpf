using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;
using System.Xml;
using System.Xml.Linq;
using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.Rolling_SUNERPContext;
using RollsMary.Data.DataContext.RollingContext;
using RollsMary.Data.RequestModels.Rolling;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Rolling {
    public class RollingInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        private string SUNERPRptConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPRptConnectionString;

        public string SetRollingCentreSourceStatus(SetRollingCentreSourceStatusRt pRt, ref string pMsg) {
            int? _errorCode = 0;
            object _obj;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _obj = _dc.SetRollingCentreSourceStatus(pRt.BaseJsonString, pRt.jsonString, pRt.bMainCompNo, pRt.ReturnResultSet, ref _errorCode, ref pMsg);
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRollingCentreSourceStatus", _ex);
                throw new Exception(_ex.Message);
            }

        }
        public List<GetRollingCenterPitLstResult> GetRollingCenterPitLst(GetRollingCenterPitLstRt pRt, ref string pMsg) {
            List<GetRollingCenterPitLstResult> _rtnList = new List<GetRollingCenterPitLstResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingCenterPitLst(pRt.pJson).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPitTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRollTranForUpdateByCageResult> GetRollTranForUpdateByCage(GetRollTranForUpdateByCageRt pRt, ref string pMsg) {
            List<GetRollTranForUpdateByCageResult> _rtnList = new List<GetRollTranForUpdateByCageResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranForUpdateByCage(pRt.pCompNo, pRt.pCageCodeIn, pRt.pLineGrp, pRt.pShift, pRt.pAgentCodeIn, pRt.pCardCode, pRt.pInDateTimeFrom,
                        pRt.pInDateTimeTo, pRt.pRefNo, pRt.pChipType, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollTranForUpdateByCage", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRollTranDtlForUpdateResult> GetRollTranDtlForUpdate(GetRollTranDtlForUpdateRt pRt, ref string pMsg) {
            List<GetRollTranDtlForUpdateResult> _rtnList = new List<GetRollTranDtlForUpdateResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranDtlForUpdate(pRt.pRollTranTranNo).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollTranDtlForUpdate", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRollTranDtlRatioResult> GetRollTranDtlRatio(GetRollTranDtlRatioRt pRt, ref string pMsg) {
            List<GetRollTranDtlRatioResult> _rtnList = new List<GetRollTranDtlRatioResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranDtlRatio(pRt.pReferRID).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollTranDtlRatio", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUTranForRollingRefResult> GetIOUTranForRollingRef(GetIOUTranForRollingRefRt pRt, ref string pMsg) {
            List<GetIOUTranForRollingRefResult> _rtnList = new List<GetIOUTranForRollingRefResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUTranForRollingRef(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pCardCode, pRt.pCurrCode).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTranForRollingRef", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUTranForRollingUpdateResult> GetIOUTranForRollingUpdate(GetIOUTranForRollingUpdateRt pRt, ref string pMsg) {
            List<GetIOUTranForRollingUpdateResult> _rtnList = new List<GetIOUTranForRollingUpdateResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUTranForRollingUpdate(pRt.pIOURefNo, pRt.pAgentCodeIn, pRt.pCurrCode).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTranForRollingUpdate", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentInfoForRollingResult> GetAgentInfoForRolling(GetAgentInfoForRollingRt pRt, ref string pMsg) {
            List<GetAgentInfoForRollingResult> _rtn = new List<GetAgentInfoForRollingResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentInfoForRolling(pRt.pCompNo, pRt.pCageCodeIn, pRt.pAgentCodeIn, pRt.pCardCode).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentInfoForRolling", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetCounterRollingRollTranResult> GetCounterRollingRollTran(GetCounterRollingRollTranRt pRt, ref string pMsg) {
            List<GetCounterRollingRollTranResult> _rtnList = new List<GetCounterRollingRollTranResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _tranNo = string.IsNullOrEmpty(pRt.pTranNo) ? "-1" : pRt.pTranNo;
                    _rtnList = _dc.GetCounterRollingRollTran(pRt.pCompNo, pRt.pLineGrp, _tranNo).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTranForRollingRef", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetForeignTranDtl_RollingResult> GetForeignTranDtl_Rolling(GetForeignTranDtl_RollingRt pRt, ref string pMsg) {
            List<GetForeignTranDtl_RollingResult> _rtnList = new List<GetForeignTranDtl_RollingResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetForeignTranDtl_Rolling(pRt.pAgentCodeIn, pRt.pForeignTourNo, pRt.pLocation, pRt.bPageSize, pRt.bPageNum).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTranDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        //action in RollTranMgmLstView
        public string SetRollingTranDtl(SetRollingTranDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                if (pRt.pData != null && pRt.pData.Count > 0) {
                    pRt.pData.ForEach(q => {
                        if (q.wShift == '\0') {
                            q.wShift = ' ';
                        }
                    });
                }
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _str = string.Empty;
                    //XElement _xmlOP = null;

                    if (IsOperateNewDbFlow() && pRt.pData != null && pRt.pData.Count > 0) {
                        string _msg = "";
                        long? pRollTranRID = 0;
                        long? pRollTranDtlRID = 0;
                        int? pNewTran = 0;
                        string _wRefNoOperate = string.Empty;
                        string _queryStr = string.Empty;
                        foreach (var obj in pRt.pData) {
                            string _refno = "";
                            _dc.GetRefNoOperate_eRollTranRecordInsertXML(obj.wTranNo, obj.wCompNo, obj.wAgentCodeIn, obj.wCardCode, obj.wSettleInstantTranNo, obj.wCurrCode, obj.wChipCode, obj.wPlayType, obj.wRefNoBPlay, ref _refno);
                            if (!String.IsNullOrWhiteSpace(_refno)) {
                                if (String.IsNullOrWhiteSpace(obj.wRefNoOperate)) {
                                    obj.wRefNoOperate = _refno;
                                } else {
                                    obj.wRefNoOperate = obj.wRefNoOperate + "," + _refno;
                                }
                            }
                            if (!string.IsNullOrEmpty(obj.wRefNoOperate)) {
                                //這裡加try..catch的原因是因為調用RollMary_Operate的時候出問題需要handle，然後繼續處理
                                List<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult> list = new List<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>();
                                try {
                                    list = OPDB_GetValue_eRollTranRecordInsertXML(new WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLRt() {
                                        pTranNo = obj.wTranNo,
                                        pRefNoOperate = obj.wRefNoOperate
                                    }, ref _queryStr, ref _msg);
                                } catch {

                                }
                                if (_msg != "OK") {
                                    _wRefNoOperate = obj.wRefNoOperate;
                                    obj.wRefNoOperate = string.Empty;
                                }
                                _str = Transform.ToXML<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>(list.ToList()).InnerXml;
                                obj.wOperateTranDtlXML = _str;
                            }

                        }
                        //if (_msg == "OK") {
                        string _pXMLStr = Transform.ToXML<GetRollTranDtl_ByRowIDResult>(pRt.pData).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        /**此處為要處理的部分，以下為Sample*/


                        //SetProcessRollTranDtl_OP For Sample
                        _dc.SetProcessRollTranDtl_OP(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref pNewTran, ref pRollTranDtlRID, ref pRollTranRID);

                        //}
                        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && !string.IsNullOrEmpty(_msg) && _msg != "OK") {
                            pRt.pData[0].wRefNoOperate = _wRefNoOperate;
                            if (pNewTran == 1) {//如果是新增的話wTran默認為pRollTranRID
                                pRt.pData[0].wTranNo = pRollTranRID.ToString();
                            }
                            CallApi_SetRollingTranDtl(pRt, pNewTran, pRollTranDtlRID, _queryStr);
                        }
                    } else {
                        string _pXMLStr = Transform.ToXML<GetRollTranDtl_ByRowIDResult>(pRt.pData).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        _dc.SetProcessRollTranDtl(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public string SetRollingTranDtlUpd(SetRollingTranDtlUpdRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetRollTranDtlForUpdateResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetProcessRollTranDtlUpd(pXML, pRt.bMainCompNo, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetOperationCounterBalAuditResult> GetOperationCounterBalAudit(GetOperationCounterBalAuditRt pRt, ref string pMsg) {
            List<GetOperationCounterBalAuditResult> _rtnList = new List<GetOperationCounterBalAuditResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperationCounterBalAudit(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pLineGrp).ToList();
                    if (IsOperateNewDbFlow() && _rtnList.Count > 0) {
                        string _msg = "";

                        WS_OPDB.OperateDbSoapClient client = new WS_OPDB.OperateDbSoapClient();
                        var amt = client.OPDB_GetShiftRollingAmt_GetOperationCounterBalAudit(new WS_OPDB.OPDB_GetShiftRollingAmt_GetOperationCounterBalAuditRt() {
                            pCompNo = pRt.pCompNo,
                            pDate = pRt.pDate,
                            pShift = pRt.pShift,
                            pExcludeAgentCodeIn = _rtnList[0].wExcludeAgentCodeIn
                        }, ref _msg);
                        if (_msg == "OK" && amt.HasValue) {
                            _rtnList.ForEach(x => x.wShiftRollingAmt = amt);
                        }
                    }
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetOperationCounterBalAudit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUTranForCounterResult> GetIOUTranForCounter(GetIOUTranForCounterRt pRt, ref string pMsg) {
            List<GetIOUTranForCounterResult> _rtnList = new List<GetIOUTranForCounterResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUTranForCounter(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pLineGrp, pRt.pTranType, pRt.pCurrCode, pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTranForCounter", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSpecialIOUTranForCounterResult> GetSpecialIOUTranForCounter(GetSpecialIOUTranForCounterRt pRt, ref string pMsg) {
            List<GetSpecialIOUTranForCounterResult> _rtnList = new List<GetSpecialIOUTranForCounterResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpecialIOUTranForCounter(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pLineGrp, pRt.pType, pRt.pTranType, pRt.pCurrCode,
                        pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();

                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecialIOUTranForCounter", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCapitalTranForCounterResult> GetCapitalTranForCounter(GetCapitalTranForCounterRt pRt, ref string pMsg) {
            List<GetCapitalTranForCounterResult> _rtnList = new List<GetCapitalTranForCounterResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCapitalTranForCounter(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pLineGrp, pRt.pType, pRt.pTranType, pRt.pCurrCode, pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();

                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCapitalTranForCounter", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRollTranDtlForCounterResult> GetRollTranDtlForCounter(GetRollTranDtlForCounterRt pRt, ref string pMsg) {
            List<GetRollTranDtlForCounterResult> _rtnList = new List<GetRollTranDtlForCounterResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranDtlForCounter(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pLineGrp, pRt.pCurrCode, pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();

                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollTranDtlForCounter", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetOperateRollingForCounterResult> GetOperateRollingForCounter(GetOperateRollingForCounterRt pRt, ref string pMsg) {
            List<GetOperateRollingForCounterResult> _rtnList = new List<GetOperateRollingForCounterResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    if (IsOperateNewDbFlow()) {
                        //Helpers.InitSysInfo.Instance.Init();
                        WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                        List<WS_OPDB.OPDB_GetValue_GetOperateRollingForCounterResult> _valueLst = _client.OPDB_GetValue_GetOperateRollingForCounter(new WS_OPDB.OPDB_GetValue_GetOperateRollingForCounterRt() {
                            pCompNo = pRt.pCompNo,
                            pCageCodeIn = pRt.pCageCodeIn,
                            pDate = pRt.pDate
                        }, ref pMsg).ToList();

                        if (pMsg == "OK") {
                            if (_valueLst != null) {
                                string _pXMLStr = Transform.ToXML<WS_OPDB.OPDB_GetValue_GetOperateRollingForCounterResult>(_valueLst).InnerXml;
                                XElement _pXml = XElement.Parse(_pXMLStr);

                                List<OP_GetValue_GetOperateRollingForCounterResult> _valueResult = _dc.OP_GetValue_GetOperateRollingForCounter(_pXml, pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pLineGrp).ToList();
                                if (_valueResult != null && _valueResult.Count > 0) {
                                    string _pXmlValueStr = Transform.ToXML<OP_GetValue_GetOperateRollingForCounterResult>(_valueResult).InnerXml;
                                    XmlElement _pXmlValue = Transform.ToXmlElement(XElement.Parse(_pXmlValueStr));
                                    var _rtnList2 = _client.OPDB_GetOperateRollingForCounter(new WS_OPDB.OPDB_GetOperateRollingForCounterRt() {
                                        pCompNo = pRt.pCompNo,
                                        pCageCodeIn = pRt.pCageCodeIn,
                                        pDate = pRt.pDate,
                                        pLineGrp = pRt.pLineGrp,
                                        bPageNum = pRt.bPageNum,
                                        bPageSize = pRt.bPageSize,
                                        pXML = _pXmlValue
                                    }, ref pMsg).ToList();
                                    if (pMsg == "OK") {
                                        List<GetLookUpResult> __lookUpList = _dc.GetLookUp().ToList();
                                        var lu = __lookUpList.Where(x => x.wType == "OPERATESITE");

                                        foreach (var item in _rtnList2) {
                                            //mLookup 2017-2-6重新放到RollsMary裡面
                                            item.wGameSiteName = lu.Where(x => x.wCode == item.wGameSite).Select(x => x.wTitle).FirstOrDefault();
                                            _rtnList.Add(item.CastWithPropertyNames<GetOperateRollingForCounterResult>());
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        _rtnList = _dc.GetOperateRollingForCounter(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pLineGrp, pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();
                    }


                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetOperateRollingForCounter", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetChipTranForCounterResult> GetChipTranForCounter(GetChipTranForCounterRt pRt, ref string pMsg) {
            List<GetChipTranForCounterResult> _rtnList = new List<GetChipTranForCounterResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetChipTranForCounter(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pLineGrp, pRt.pType, pRt.pTranType, pRt.pCurrCode, pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();

                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChipTranForCounter", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCounterBalResult> GetCounterBal(GetCounterBalRt pRt, ref string pMsg) {
            List<GetCounterBalResult> _rtnList = new List<GetCounterBalResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterBal(pRt.pType, pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pCounter, pRt.pTranNo, pRt.pNNChip_Cur, pRt.pNNChip_Safes, pRt.pCChip_Cur, pRt.pCChip_Safes, pRt.pCompCapital, pRt.pCompCapital_Lend, pRt.pStoreChip_Lend, pRt.pCash, pRt.pCheque, pRt.pIOU, pRt.pLineGrp).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterBal", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCounterChipTranListResult> GetCounterChipTranLst(GetCounterChipTranLstRt pRt, ref string pMsg) {
            List<GetCounterChipTranListResult> _rtnList = new List<GetCounterChipTranListResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterChipTranList(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pType, pRt.pLineGrp).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterChipTranLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCounterBalAuditResult> GetCounterBalAudit(GetCounterBalAuditRt pRt, ref string pMsg) {
            List<GetCounterBalAuditResult> _rtnList = new List<GetCounterBalAuditResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterBalAudit(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pLineGrp, pRt.pUpdBy).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterBalAudit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetCounterChipTranResult> GetCounterChipTran(GetCounterChipTranRt pRt, ref string pMsg) {
            List<GetCounterChipTranResult> _rtnList = new List<GetCounterChipTranResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterChipTran(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pType, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterChipTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCounterChipTranV2Result> GetCounterChipTranV2(GetCounterChipTranV2Rt pRt, ref string pMsg) {
            List<GetCounterChipTranV2Result> _rtnList = new List<GetCounterChipTranV2Result>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _rtnList = _dc.GetCounterChipTranV2(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pType, pRt.pLineGrp, pRt.pCurrCode).ToList();

                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterChipTranV2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCounterRollInfoResult> GetCounterRollInfo(GetCounterRollInfoRt pRt, ref string pMsg) {
            List<GetCounterRollInfoResult> _rtnList = new List<GetCounterRollInfoResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _rtnList = _dc.GetCounterRollInfo(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pLineGrp, pRt.pGroupByCardCode).ToList();

                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterRollInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCounterBalDtlResult> GetCounterBalDtl(GetCounterBalDtlRt pRt, ref string pMsg) {
            List<GetCounterBalDtlResult> _rtnList = new List<GetCounterBalDtlResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterBalDtl(pRt.wTranNo, pRt.wItemCode, pRt.wChipCode).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterBalDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public string SetOperationCounterBal(SetOperationCounterBalRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetOperationCounterBalAuditResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCounterBalAudit(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetCounterBalDetailsResult> GetCounterBalDetails(GetCounterBalDetailsRt pRt, ref string pMsg) {
            List<GetCounterBalDetailsResult> _rtnList = new List<GetCounterBalDetailsResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterBalDetails(pRt.pLineGrp, pRt.pCompNo, pRt.pCageCodeIn, pRt.pYearMth, pRt.pCounterChipCode, pRt.pShowType).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterBalDetails", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public long SetCounterBalDtl(SetCounterBalDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            long _rowID = -1;
            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    List<GetCounterBalDtlResult> _lst = new List<GetCounterBalDtlResult>();
                    _lst.Add(pRt.pData);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCounterBalDtlResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    if (pRt.bActionType == 'I')
                        _rowID = (long)_dc.SetCounterBalDtl(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault().RowID;
                    else if (pRt.bActionType == 'D' || pRt.bActionType == 'U')
                        _dc.SetCounterBalDtl(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rowID;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string UpdateRollTranDtlOperate(UpdateRollTranDtlOperateRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    XElement _pXml = null;
                    if (IsOperateNewDbFlow()) {
                        WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                        List<WS_OPDB.OPDB_GetValue_UpdateRollTranDtlOperateResult> _rtnList = _client.OPDB_GetValue_UpdateRollTranDtlOperate(pRt.pOperateRefNo, ref pMsg).ToList();
                        if (pMsg == "OK") {
                            string _pXMLStr = Transform.ToXML<WS_OPDB.OPDB_GetValue_UpdateRollTranDtlOperateResult>(_rtnList).InnerXml;
                            _pXml = XElement.Parse(_pXMLStr);
                        } else {
                            return pMsg;
                        }
                    }

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.UpdateRollTranDtlOperate(pRt.bMainCompNo, pRt.pCompNo, pRt.pRollTranTranNo, pRt.pCardCode, pRt.pOperateRefNo, pRt.pForeignRefNo, pRt.pBPlayRefNo, pRt.pTableCheckOut, pRt.pTips, pRt.pWinLoss, pRt.pUpdBy, pRt.pSkipChecking, _pXml, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCounterRollingRollTranResult> GetRollingTran(GetRollingTranRt pRt, ref string pMsg) {
            List<GetCounterRollingRollTranResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterRollingRollTran(pRt.pCompNo, pRt.pLineGrp, string.IsNullOrEmpty(pRt.pTranNo) ? "-1" : pRt.pTranNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranDtlByTranNoResult> GetRollTranDtlByTranNo(GetRollingTranDtlByTranNoRt pRt, ref string pMsg) {
            List<GetRollTranDtlByTranNoResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranDtlByTranNo(string.IsNullOrEmpty(pRt.pTranNo) ? "-1" : pRt.pTranNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRollTranDtlByTranNo_PrintResult> GetRollTranDtlByTranNo_Print(GetRollingTranDtlByTranNoRt pRt, ref string pMsg) {
            List<GetRollTranDtlByTranNo_PrintResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranDtlByTranNo_Print(pRt.pTranNo, pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranDtlByTranNo_CheckOutResult> GetRollTranDtlByTranNo_CheckOut(GetRollingTranDtlByTranNoRt pRt, ref string pMsg) {
            List<GetRollTranDtlByTranNo_CheckOutResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranDtlByTranNo_CheckOut(string.IsNullOrEmpty(pRt.pTranNo) ? "-1" : pRt.pTranNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCounterRollingPrincipalDtlResult> GetCounterRollingPrincipalDtl(GetCounterRollingPrincipalDtlRt pRt, ref string pMsg) {
            List<GetCounterRollingPrincipalDtlResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterRollingPrincipalDtl(string.IsNullOrEmpty(pRt.pTranNo) ? "-1" : pRt.pTranNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public class OPReTryModel {
            public string wTranNo { get; set; }
            public string wOperateRefNo { get; set; }
            public long wOperateRefRid { get; set; }
            public long wRollTranDtlRID { get; set; }
        }


        public List<SetRollingV2Result> SetRollingV2(SetRollingBatchRt pRt, ref int? pErrCode, ref string pMsg) {
            string _queryStr = string.Empty;
            string _msg = "";
            List<OPReTryModel> _opList = new List<OPReTryModel>();

            List<SetRollingV2Result> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {

                    NationModel NationData = pRt.pNationModel;
                    if (NationData.wProvinceCode == "" && // 無入
                        NationData.wNationality == "CHN" && // 要係中國先check
                                                            //pRt.pRollingModel.RollingDtl.FirstOrDefault().wRefNoOperate == "" && // 唔係營運數
                                                            //pRt.pRollingModel.RollingDtl.FirstOrDefault().wRefNoForeign == "" && // 唔係海外數
                                                            //pRt.pRollingModel.RollingDtl.FirstOrDefault().wTelbSessionID == null && // 唔係電投數
                        pRt.pRollingModel.RollingHdr.FirstOrDefault().wIsSkipNation == 'N') {
                        pMsg = Lang.txtMissingNationErrMsg;
                    } else {
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        List<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult> list = new List<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>();

                        if (pRt.pRollingModel.RollingDtl.Where(q => string.IsNullOrEmpty(q.wRefNoOperate) == false).Count() > 0) {
                            foreach (var item in pRt.pRollingModel.RollingDtl.Where(q => string.IsNullOrEmpty(q.wRefNoOperate) == false)) {
                                try {
                                    _msg = "";
                                    list = OPDB_GetValue_eRollTranRecordInsertXML(new WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLRt() {
                                        pTranNo = item.wTranNo,
                                        pRefNoOperate = item.wRefNoOperate
                                    }, ref _queryStr, ref _msg);

                                    if (list.Count() == 0) {
                                        pMsg = "營運單不正確";
                                        throw new Exception(pMsg);
                                    }
                                    //else {
                                    //    _opList.Add(new OPReTryModel() { wTranNo = item.wTranNo, pRollTranDtlRID = item.wTranRowID, wOperateRefNo = item.wRefNoOperate, wOperateRefRid = list.FirstOrDefault().RowID });
                                    //}
                                } catch {
                                    pMsg = "營運單不正確";
                                    throw new Exception(pMsg);
                                }
                            }
                        }

                        List<RollingHeaderModel> _rollHdrLst = new List<RollingHeaderModel>();
                        List<RollingDetailModel> _rollDtlLst = new List<RollingDetailModel>();
                        List<PitRequestModel> _pitRequest = new List<PitRequestModel>();

                        _rollHdrLst = pRt.pRollingModel.RollingHdr;
                        _rollDtlLst = pRt.pRollingModel.RollingDtl;
                        _pitRequest = pRt.pRollingModel.PitRequest;

                        XElement pHeaderXML = null;
                        XElement pDetailXML = null;
                        XElement pPitRequest = null;
                        XElement pOpListXML = null;

                        string _pHdrXMLStr = Transform.ToXML<RollingHeaderModel>(_rollHdrLst).InnerXml;
                        string _pDtlXMLStr = Transform.ToXML<RollingDetailModel>(_rollDtlLst).InnerXml;
                        string _pOPXMLStr = Transform.ToXML<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>(list).InnerXml;

                        pHeaderXML = XElement.Parse(_pHdrXMLStr);
                        pDetailXML = XElement.Parse(_pDtlXMLStr);
                        pOpListXML = XElement.Parse(_pOPXMLStr);

                        if (_pitRequest != null) {
                            string _pPitXMLStr = Transform.ToXML<PitRequestModel>(_pitRequest).InnerXml;
                            pPitRequest = XElement.Parse(_pPitXMLStr);
                        }


                        _rtnList = _dc.SetRollingV2(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pBatchGuid, ref pHeaderXML, ref pDetailXML, pPitRequest, pOpListXML, ref pErrCode, ref pMsg).ToList();

                        if (pMsg == "") {
                            string _action = pRt.pNationModel.wActionType ?? "";
                            if (_action != "") {
                                pRt.pNationModel.wRollCompNo = pRt.pCompNo;

                                UpdateAgentNation(pRt.pNationModel, pRt.bMainCompNo ?? 0, ref pMsg);
                            }
                        }
                    }

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void ERollTranRecordInsertXML(ERollTranRecordInsertXMLRt pRt, ref int? pErrCode, ref string pMsg, ref long? pRollTranDtlRID, ref long? pRollTranRID, ref string pAgentMsg) {

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    XElement _xmlOP = null;
                    XElement pXML = null;
                    string _str = string.Empty;
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    GetRollTranDtlByTranNoResult TranNoResultData = pRt.pData.FirstOrDefault();
                    NationModel NationData = pRt.pNationModel;
                    if (NationData.wProvinceCode == "" && // 無入
                        NationData.wNationality == "CHN" && // 要係中國先check
                        TranNoResultData.wRefNoOperate == "" && // 唔係營運數
                        TranNoResultData.wRefNoForeign == "" && // 唔係海外數
                        TranNoResultData.wTelbSessionID == null && // 唔係電投數
                        TranNoResultData.wIsSkipNation == 'N') {
                        pMsg = Lang.txtMissingNationErrMsg;
                    } else {
                        if (IsOperateNewDbFlow() && pRt.pData != null && pRt.pData.Count > 0) {
                            string _refno = "";
                            string _msg = "";
                            string _wRefNoOperate = string.Empty;
                            int? _pNewTran = 0;
                            string _queryStr = string.Empty;
                            var obj = pRt.pData[0];
                            _dc.GetRefNoOperate_eRollTranRecordInsertXML(obj.wTranNo, obj.wCompNo, obj.wAgentCodeIn, obj.wCardCode, obj.wSettleInstantTranNo, obj.wCurrCode, obj.wChipCode, obj.wPlayType, obj.wRefNoBPlay, ref _refno);
                            if (!String.IsNullOrWhiteSpace(_refno)) {
                                if (String.IsNullOrWhiteSpace(obj.wRefNoOperate)) {
                                    obj.wRefNoOperate = _refno;
                                } else {
                                    obj.wRefNoOperate = obj.wRefNoOperate + "," + _refno;
                                }
                            }

                            if (!string.IsNullOrEmpty(obj.wRefNoOperate)) {
                                //這裡加try..catch的原因是因為調用RollMary_Operate的時候出問題需要handle，然後繼續處理
                                List<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult> list = new List<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>();
                                try {
                                    list = OPDB_GetValue_eRollTranRecordInsertXML(new WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLRt() {
                                        pTranNo = obj.wTranNo,
                                        pRefNoOperate = obj.wRefNoOperate
                                    }, ref _queryStr, ref _msg);
                                } catch {

                                }
                                if (_msg != "OK") {
                                    _wRefNoOperate = obj.wRefNoOperate;
                                    obj.wRefNoOperate = string.Empty;//通過SysRetryProcess更新相關的部分.
                                }
                                _str = Transform.ToXML<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>(list.ToList()).InnerXml;
                                _xmlOP = XElement.Parse(_str);
                            }
                            string _pXMLStr = Transform.ToXML<GetRollTranDtlByTranNoResult>(pRt.pData).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            //eRollTranRecordInsertXML_OP  For demo
                            _dc.eRollTranRecordInsertXML_OP("", ref pErrCode, ref pMsg, "Y", pRt.pCompNo, pXML, _xmlOP, ref pRollTranDtlRID, ref pRollTranRID, ref _pNewTran);

                            if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && !string.IsNullOrEmpty(_msg) && _msg != "OK") {
                                //寫入SysRetryProcess
                                obj.wRefNoOperate = _wRefNoOperate;
                                if (_pNewTran == 1) {//如果是新增的話wTran默認為pRollTranRID
                                    obj.wTranNo = pRollTranRID.ToString();
                                }
                                CallApi_ERollTranRecordInsertXML(pRt, pRollTranDtlRID, _pNewTran, _queryStr);
                            }



                        } else {
                            string _pXMLStr = Transform.ToXML<GetRollTranDtlByTranNoResult>(pRt.pData).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _dc.eRollTranRecordInsertXML("", ref pErrCode, ref pMsg, "Y", pRt.pCompNo, pXML, ref pRollTranDtlRID, ref pRollTranRID);
                        }

                        string _action = pRt.pNationModel.wActionType ?? "";
                        if (_action != "") {
                            pRt.pNationModel.wRollCompNo = pRt.pCompNo;
                            pRt.pNationModel.wRollTranDtlRID = pRollTranDtlRID ?? 0;

                            UpdateAgentNation(pRt.pNationModel, pRt.bMainCompNo ?? 0, ref pAgentMsg);
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                //return pRollTranDtlRID;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCounterRollingResult> SetCounterRolling(SetCounterRollingRt pRt, ref string pGUID, ref int? pErrCode, ref string pMsg, ref long? pRollTranDtlRID, ref long? pRollTranRID) {
            List<SetCounterRollingResult> _rtnList = new List<SetCounterRollingResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pRollingOPXML = null;
                    string _str = string.Empty;


                    XElement pRollingXML = null;
                    string _pXMLStr = Transform.ToXML<GetRollTranDtlByTranNoResult>(pRt.pRollingXML).InnerXml;
                    pRollingXML = XElement.Parse(_pXMLStr);


                    XElement pTransferXML = null;
                    if (pRt.pIsTransfer == 'Y') {
                        string _pTransferXMLStr = AcsUtils.TransferCentre_ToXML(pRt.pTransferXML).InnerXml;
                        pTransferXML = XElement.Parse(_pTransferXMLStr);
                    }

                    if (IsOperateNewDbFlow() && pRt.pRollingXML != null && pRt.pRollingXML.Count > 0) {
                        string _refno = "";
                        string _msg = "";
                        string _wRefNoOperate = string.Empty;
                        int? _pNewTran = 0;
                        string _queryStr = string.Empty;
                        var obj = pRt.pRollingXML[0];
                        _dc.GetRefNoOperate_eRollTranRecordInsertXML(obj.wTranNo, obj.wCompNo, obj.wAgentCodeIn, obj.wCardCode, obj.wSettleInstantTranNo, obj.wCurrCode, obj.wChipCode, obj.wPlayType, obj.wRefNoBPlay, ref _refno);
                        if (!String.IsNullOrWhiteSpace(_refno)) {
                            if (String.IsNullOrWhiteSpace(obj.wRefNoOperate)) {
                                obj.wRefNoOperate = _refno;
                            } else {
                                obj.wRefNoOperate = obj.wRefNoOperate + "," + _refno;
                            }
                        }

                        if (!string.IsNullOrEmpty(obj.wRefNoOperate)) {
                            //這裡加try..catch的原因是因為調用RollMary_Operate的時候出問題需要handle，然後繼續處理
                            List<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult> list = new List<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>();
                            try {
                                list = OPDB_GetValue_eRollTranRecordInsertXML(new WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLRt() {
                                    pTranNo = obj.wTranNo,
                                    pRefNoOperate = obj.wRefNoOperate
                                }, ref _queryStr, ref _msg);
                            } catch {

                            }
                            if (_msg != "OK") {
                                _wRefNoOperate = obj.wRefNoOperate;
                                obj.wRefNoOperate = string.Empty;//通過SysRetryProcess更新相關的部分.
                            }
                            _str = Transform.ToXML<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>(list.ToList()).InnerXml;
                            pRollingOPXML = XElement.Parse(_str);
                        }
                        _rtnList = _dc.SetCounterRolling(pRt.bMainCompNo, pRollingXML, pRollingOPXML, pTransferXML, pRt.bNonceToken, pRt.pTryRun, ref pGUID, pRt.pIsTransfer, ref pErrCode, ref pMsg, ref pRollTranRID, ref pRollTranDtlRID).ToList();

                        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && !string.IsNullOrEmpty(_msg) && _msg != "OK") {
                            //寫入SysRetryProcess
                            obj.wRefNoOperate = _wRefNoOperate;
                            if (_pNewTran == 1) {//如果是新增的話wTran默認為pRollTranRID
                                obj.wTranNo = pRollTranRID.ToString();
                            }
                            ERollTranRecordInsertXMLRt _rollTranRecordInsertXMLRt = new ERollTranRecordInsertXMLRt() { pData = pRt.pRollingXML, pCompNo = pRt.pCompNo };
                            CallApi_ERollTranRecordInsertXML(_rollTranRecordInsertXMLRt, pRollTranDtlRID, _pNewTran, _queryStr);
                        }

                    } else {
                        _rtnList = _dc.SetCounterRolling(pRt.bMainCompNo, pRollingXML, pRollingOPXML, pTransferXML, pRt.bNonceToken, pRt.pTryRun, ref pGUID, pRt.pIsTransfer, ref pErrCode, ref pMsg, ref pRollTranRID, ref pRollTranDtlRID).ToList();
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCounterRollingCheckOut", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetTelebetRollingRequest(SetTelebetRollingRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }


            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetTelebetRollingRequestResult> _lst = new List<GetTelebetRollingRequestResult>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetRollingRequestResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    // if (pRt.bActionType.ToString() == ConstantString.ACTIONTYPE_INSERT)
                    _dc.SetTelebetRollingRequest(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, pRt.pRequestUpdBy, pRt.pUpdateBy, ref pErrCode, ref pMsg, ref _rtnRowId);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetTelebetRollingRequestResult> GetTelebetRollingRequest(GetTelebetRollingRequestRt pRt, ref string pMsg) {

            List<GetTelebetRollingRequestResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetRollingRequest(pRt.pCompno, pRt.pCageCodeIn, pRt.pChipCode, pRt.pCurrCode).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetRollingRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public string CounterRollOutSide(CounterRollOutSideRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //XElement pXML = null;
                    //string _pXMLStr = Transform.ToXML<GetRollTranDtlByTranNoResult>(pRt.pData).InnerXml;
                    //pXML = XElement.Parse(_pXMLStr);
                    //_dc.eRollTranRecordInsertXML("", ref pErrCode, ref pMsg, "Y", pRt.pCompNo, pXML);
                    //_dc.CounterRollOutSide(pRt.pCompNo, pRt.pTranNo, pRt.pAgentCodeIn, pRt.pLocation, pRt.pUpdBy, pRt.pOutDateTime, ref pErrCode, ref pMsg);
                    XElement pXML = null;
                    string _pXMLStr;
                    XmlDocument _xdoc = new XmlDocument();
                    XmlNode _rootNode = _xdoc.CreateElement("DataSet");
                    _xdoc.AppendChild(_rootNode);
                    Set_SubAttribute<AgentAcTypeUDSubmitJobModel>(new List<AgentAcTypeUDSubmitJobModel>() { pRt.pAgentAcTypeUDSubmitJobModel }, "Record", _xdoc, _rootNode);

                    System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);

                    _pXMLStr = _xdoc.InnerXml;

                    pXML = XElement.Parse(_pXMLStr);

                    _dc.CounterRollOutSide(pRt.pCompNo, pRt.pTranNo, pRt.pAgentCodeIn, pRt.pLocation, pRt.pUpdBy, pRt.pOutDateTime, pXML, "DailyAgentAccountTypeUpDown", ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private static void Set_SubAttribute<T>(List<T> pList, string pElementName, XmlDocument _xdoc, XmlNode _rootNode) where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;

            foreach (var _rec in pList) {
                XmlNode _recNode = _xdoc.CreateElement(pElementName);

                foreach (var _fld in _tp) {
                    if (_fld.GetValue(_rec, null) != null) {
                        //if (_fld.GetValue(_rec, null) is List<TransferModelDtl>) {
                        //    Set_SubAttribute((List<TransferModelDtl>)_fld.GetValue(_rec, null), "TransferModelDtl", _xdoc, _rootNode);
                        //}
                        //else
                        _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                    }
                }
                _rootNode.AppendChild(_recNode);
            }
        }
        private static XmlAttribute Get_Attribute(XmlDocument _xdoc, object _rec, System.Reflection.PropertyInfo _fld) {
            XmlAttribute _attribute = _xdoc.CreateAttribute(_fld.Name);

            if (_fld.GetValue(_rec, null) is DateTime)
                _attribute.Value = ((DateTime)_fld.GetValue(_rec, null)).ToString(ConstantString.STR_DATETIME_LONG);
            else if (_fld.GetValue(_rec, null) is Byte[])
                _attribute.Value = (_fld.GetValue(_rec, null) as Byte[] == null) ? null : Convert.ToBase64String(_fld.GetValue(_rec, null) as Byte[]);
            else
                _attribute.Value = _fld.GetValue(_rec, null).ToString();

            return _attribute;
        }

        public List<GetCompSummaryResult> GetCompSummary(GetCompSummaryRt pRt, ref string pMsg) {
            List<GetCompSummaryResult> _rtnList = new List<GetCompSummaryResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _rtnList = _dc.GetCompSummary(pRt.pCompNo, pRt.pCageCodeIn, pRt.pLineGrp, pRt.pType, pRt.pCurrCode).ToList();

                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterRollInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCompSummaryTotalResult> GetCompSummaryTotal(GetCompSummaryTotalRt pRt, ref string pMsg) {
            List<GetCompSummaryTotalResult> _rtnList = new List<GetCompSummaryTotalResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _rtnList = _dc.GetCompSummaryTotal(pRt.pCompNo, pRt.pCageCodeIn, pRt.pLineGrp, pRt.pType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterRollInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public string SetCounterBal(SetCounterBalRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCounterBalAuditResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCounterBalAudit(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region "CounterBalV2"
        /// <summary>
        /// Menu:轉碼->櫃數表V2--> 金額  Get/Save
        /// Wcf.QuerySP.cs->GetCounterBalV2
        /// </summary>
        /// <returns></returns>

        public List<SetCounterBalV3Result> SetCounterBalV3(SetCounterBalV3Rt pRt, ref string pMsg) {
            List<SetCounterBalV3Result> _rtnList = new List<SetCounterBalV3Result>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _rtnList = _dc.SetCounterBalV3(pRt.pType, pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pCounter, pRt.pTranNo, pRt.pNNChip_Cur, pRt.pNNChip_Safes,
                        pRt.pCChip_Cur, pRt.pCChip_Safes, pRt.pCompCapital, pRt.pCompCapital_Lend, pRt.pStoreChip_Lend, pRt.pCash, pRt.pCheque, pRt.pIOU, pRt.pLineGrp,
                        pRt.pShowType, pRt.pCounterChipCode, pRt.pUpdBy).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCounterBalV3", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        /// <summary>
        /// Menu:轉碼->櫃數表V2-->ListView轉碼列表
        /// Old Code: Wcf.QuerySP.cs-> GetCounterRollInfoV2
        /// </summary>
        public List<GetCounterRollInfoV2Result> GetCounterRollInfoV2(GetCounterRollInfoV2Rt pRt, ref string pMsg) {
            List<GetCounterRollInfoV2Result> _rtnList = new List<GetCounterRollInfoV2Result>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _rtnList = _dc.GetCounterRollInfoV2(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pLineGrp, pRt.pGroupByCardCode, pRt.pCounterChipCode, pRt.pShowType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterRollInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        /// <summary>
        /// Menu:轉碼->櫃數表V2-->帳戶日結表
        /// Old Code:Wcf.QuerySP.cs-> GetCounterBalAuditV2
        /// </summary>
        public List<GetCounterBalAuditV2Result> GetCounterBalAuditV2(GetCounterBalAuditV2Rt pRt, ref string pMsg) {
            List<GetCounterBalAuditV2Result> _rtnList = new List<GetCounterBalAuditV2Result>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _rtnList = _dc.GetCounterBalAuditV2(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pLineGrp, pRt.pUpdBy, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterRollInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        /// <summary>
        /// Menu:轉碼->櫃數表V2-->
        /// Old Code:Wcf.QuerySP.cs-> GetCounterCustChipTran
        /// </summary>
        public List<GetCounterCustChipTranResult> GetCounterCustChipTran(GetCounterCustChipTranRt pRt, ref string pMsg) {
            List<GetCounterCustChipTranResult> _rtnList = new List<GetCounterCustChipTranResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _rtnList = _dc.GetCounterCustChipTran(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pType, pRt.pLineGrp, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetGetCounterCustChipTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        /// <summary>
        /// Menu:轉碼->櫃數表V2-->晚更及非B櫃數表 保存(SelectedShift == "3" && CounterBalV2Rt.pShowType != "B")
        /// </summary>
        public List<long> SetCounterBalAuditV2(SetCounterBalAuditV2Rt pRt, ref int? pErrCode, ref string pMsg) {
            List<long> _rtnList = new List<long>();
            List<SetCounterBalAuditResult> _resultList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCounterBalAuditV2Result>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _resultList = _dc.SetCounterBalAudit(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    if (_resultList != null) {
                        _resultList.ForEach(e => _rtnList.Add(e.RowID ?? 0));
                    }

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetCompSummaryTotal_AppsPayResult> GetCompSummaryTotal_AppsPay(GetCompSummaryTotal_AppsPayRt pRt, ref string pMsg) {
            List<GetCompSummaryTotal_AppsPayResult> _rtnList = new List<GetCompSummaryTotal_AppsPayResult>();

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _rtnList = _dc.GetCompSummaryTotal_AppsPay(pRt.pCompNo, pRt.pCageCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterRollInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        #endregion "CounterBalV2"

        public List<GetRemoteOperationResult> GetRemoteOperation(GetRemoteRollingLstRt pRt, ref string pMsg) {
            var _resultList = new List<GetRemoteOperationWhereStatusAndTypeResult>();
            var _rtnList = new List<GetRemoteOperationResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _resultList = _dc.GetRemoteOperationWhereStatusAndType(pRt.wCompNo, pRt.bPageNum, pRt.bPageSize).ToList();
                    if (_resultList != null) {
                        _resultList.ForEach(_ro => {
                            var _rdd = (GetRemoteOperationResult)JsonConvert.DeserializeObject(_ro.wData, typeof(GetRemoteOperationResult));
                            _rdd.RowID = _ro.RowID;
                            _rdd.wTypeName = Lang.ResourceManager.GetString(_ro.wType);
                            _rdd.wAgentCode = _ro.wAgentCode;
                            _rdd.wCompName = _ro.wCompName;
                            _rdd.wStatus = _ro.wStatus.ToString();
                            _rdd.wRequestUpdByName = _ro.wRequestUpdByName;
                            _rdd.wRequestDtStr = _ro.wRequestDt.ToString(ConstantString.STR_DATEMINUTE);
                            _rdd.wIsNeededAddCapital = _ro.wIsNeededAddCapital ?? false;
                            _rdd.wType = _ro.wType;
                            _rdd.wCnt = _ro.wRecordCount ?? 0;

                            _rdd.Init();
                            _rtnList.Add(_rdd);
                        });
                    }

                }
                pMsg = "OK";
                return _rtnList;
                //return _resultList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int SetActionRemoteOperation(SetActionRemoteOperationRt pRt, ref string pMsg) {
            int _rtn = -1;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.SetActionRemoteOperation(pRt.wRowID, pRt.wUpdateUserRid, pRt.wStatus, DateTime.UtcNow.AddHours(8));
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetActionRemoteRollingResult GetActionRemoteRolling(GetActionRemoteRollingRt pRt, ref string pMsg) {
            var _rtn = new GetActionRemoteRollingResult();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var Lst = _dc.GetActionRemoteRolling(pRt.wRowID, pRt.wIsPending, pRt.wAgentCodeIn, pRt.wActionUser, pRt.wCompNo, pRt.wIsAddCaptial, pRt.wRollAmt, pRt.wMarkerAmt, pRt.wStoreMarkerAmt, pRt.wChipAmt, pRt.wCashAmt, pRt.wCapitalAmt, pRt.wIOUAmt, pRt.wCIOUAmt, pRt.wIOURefNo, pRt.wIsIVR, pRt.wIsCustomer, pRt.wCardCode, pRt.wChipAgentCode, pRt.wTableCodeIn, pRt.wAgentCode, pRt.wUpdateUserRid, ref pMsg).ToList();
                    _rtn = Lst.FirstOrDefault();
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetCustomerChipTranForCounterResult> GetCustomerChipTranForCounter(GetCustomerChipTranForCounterRt pRt, ref string pMsg) {
            var _rtn = new List<GetCustomerChipTranForCounterResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCustomerChipTranForCounter(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pLineGrp, pRt.pType, pRt.pTranType, pRt.pCurrCode, pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentBPlayRollInfoResult> GetAgentBPlayRollInfo(GetAgentBPlayRollInfoRt pRt, ref string pMsg) {
            List<GetAgentBPlayRollInfoResult> _rtn = new List<GetAgentBPlayRollInfoResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentBPlayRollInfo(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pRollTranNo).ToList();
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetRollingCashResult> GetRollingCash(GetRollingCashRt pRt, ref string pMsg) {
            List<GetRollingCashResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingCash(pRt.pRollTranDtlRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void UpdateTelbStatus(UpdateTelbStatusRt pRt, ref string pCode, ref string pMsg) {
            try {
                //pRtnStatus - S = Approve, F = Reject
                string _apiName = pRt.pRolling >= 0 ? "FundInReadyFastSuccess" : "FundOutReady";
                bool _ApiCallSuccess = false;
                //long _sessionID = -1;
                char _callBackStatus = 'F';
                char? _isSCGunner = null;
                long? _pRtnRequestRid = 0;
                long? _pRtnSessionID = 0;
                int _errCd = -1;
                /*
                bool _extNoChk = false;
                int _extNo = 0;

                if (pRt.pRtnStatus == 'S' && (pRt.pLogType == "BUYCHIP" || pRt.pLogType == "BUYCHIPONCE")) {
                    _extNo = GetTelebetExtNo(pRt.pCompNo);
                    _extNoChk = CallTelebetExtNo(_extNo, pRt.pTelSMS, pRt.pTelebetRid);
                }
                */

                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    if (pRt.pLogType == "ADDCAPITAL") {
                        pRt.pLogType = "BUYCHIP";
                    }

                    _dc.ActionTelebetMovement('U', pRt.pLogType, pRt.pOperateType, pRt.pTelbCustId, pRt.pSessionID,
                        pRt.pRollTranID, pRt.pRolling, null, null, null, null, null, pRt.pCurrCode, pRt.pRtnStatus,
                        pRt.pTelebetRid.ToString(), pRt.pUpdBy, pRt.pReservationRid, "Y", ref pCode, ref pMsg, ref _pRtnRequestRid, ref _pRtnSessionID);//2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注,默认为Y

                    if (pRt.pLogType == "BUYCHIP") {
                        _ApiCallSuccess = CallTelebet(_apiName, pRt.pSessionID ?? -1, pRt.pRollTranID ?? -1, pRt.pRolling, pRt.pTelSMS, pRt.pCreditType, pRt.pTelebetRid, pRt.pCurrCode, pRt.pTelbCustId, pRt.pExtNo, ref _isSCGunner);
                        //_sessionID = pRt.pSessionID ?? -1;
                        _callBackStatus = (_ApiCallSuccess == true) ? 'S' : 'F';
                    } else if (pRt.pLogType == "BUYCHIPONCE") {
                        _errCd = CallPreFundInFastSuccess(pRt.pCompNo, pRt.pCageCodeIn, pRt.pSessionID ?? -1, pRt.pRollTranID ?? -1, pRt.pRolling, pRt.pTelSMS, pRt.pCreditType, pRt.pTelebetRid, pRt.pCurrCode, pRt.pTelbCustId, pRt.pExtNo, ref _isSCGunner);
                        _callBackStatus = (_errCd == 0) ? 'S' : 'F';
                        //_sessionID = pRt.pSessionID ?? -1;
                    }

                    if (_callBackStatus == 'S' && pRt.pRefNoOperate != "") {
                        CallUpdateOpTelbSession(pRt.pSessionID, pRt.pTelebetRid);
                    }

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.UpdateTelbStatus(pRt.pLogType, pRt.pTelebetRid, pRt.pOperateType, pRt.pTelbCustId, pRt.pSessionID, pRt.pRollTranID,
                        pRt.pRolling, pRt.pRtnStatus, pRt.pRtnResponse, pRt.pUpdBy, pRt.pCurrCode, _callBackStatus, _isSCGunner, ref pCode, ref pMsg);
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UpdateTelbStatus", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void PropsChipFundIn(PropsChipFundInRt pRt, ref int? pCode, ref string pMsg) {
            try {
                SCMv2APIRespModel _scmAPIModel = new SCMv2APIRespModel();
                long? _rtnRowId = null;

                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    //Call SCM Fundin PropsChip
                    //2019-03-31 加上越南皇冠 HKDCNYB Call V3
                    if (pRt.pIsEnableSCMv3 == "Y" && (pRt.pChipCode == "EB" || pRt.pChipCode == "TB" || pRt.pChipCode == "EC" || pRt.pChipCode == "NEB" ||
                                (pRt.pCompNo == 51 && pRt.pChipCode == "HKDCNYB"))) {
                        //2019-01-30 R#55062 Fix Bug 發現AdminFundInProgZoneWallet取值是現金碼， 而實際上應該是泥碼， 所以將現金碼&泥碼調換（regularChip 是現金碼, rollingChip 是泥碼）
                        //2019-01-31    R#55062 Fix Bug 發現AdminFundInProgZoneWallet 有重複fundInOutId, 所以改 pRollTranRid-->pFundInTranRid 
                        //2019-02-19  OP#25666  加上pChipCode = "EC" 或 "NEB"時 Call CallPreFundInForZoneSCMv3 API 參數systemCd = "V2"
                        //_scmAPIModel = CallPreFundInForZoneSCMv3(pRt.pCompNo, pRt.pCageCodeIn, (pRt.pChipCode == "EB" || pRt.pChipCode == "EC" || pRt.pChipCode == "NEB") ? "V2" : "V1", pRt.pFundInTranRid, 0, pRt.pAmount, pRt.pEPlayType);
                        //2019-03-06  原本跟pChipCode， 改爲跟EPlayType
                        _scmAPIModel = CallPreFundInForZoneSCMv3(pRt.pCompNo, pRt.pCageCodeIn, (pRt.pEPlayType == "EB") ? "V2" : "V1", pRt.pFundInTranRid, 0, pRt.pAmount, pRt.pEPlayType);

                        //_scmAPIModel = CallPreFundInForZoneSCMv3(pRt.pCompNo, pRt.pCageCodeIn, pRt.pChipCode == "EB" ? "V2" : "V1", pRt.pRollTranRid, pRt.pAmount, 0);
                    } else {
                        _scmAPIModel = CallPreFundInForZone(pRt.pCompNo, pRt.pCageCodeIn, pRt.pRollTranRid, pRt.pFundInTranRid, pRt.pTranType, pRt.pAmount, pRt.pCurrCode, pRt.pChipCode, pRt.pEPlayType);
                    }

                    //Update PropsChipTran Status and rollTranRid
                    List<GetPropsChipTranResult> _lst = new List<GetPropsChipTranResult>();
                    GetPropsChipTranResult _data = new GetPropsChipTranResult();
                    _data = _dc.GetPropsChipTran(pRt.pCompNo, pRt.pCageCodeIn, null, null, pRt.pChipCode, pRt.pCurrCode, null, null, 1, int.MaxValue).Where(w => w.RowID == pRt.pFundInTranRid).FirstOrDefault();
                    _data.wRollTranRid = pRt.pRollTranRid;

                    if (_scmAPIModel.errCd == 0) {
                        _data.wResponseStatus = 'S';
                    } else {
                        _data.wResponseStatus = 'F';
                    }
                    _lst.Add(_data);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetPropsChipTranResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetPropsChipTran(pXML, 'U', pRt.bMainCompNo, pRt.bNonceToken, pRt.pUpdateBy, ref pCode, ref pMsg, ref _rtnRowId);

                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("PropsChipFundIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetTelebetExtNo(int pCompNo, string pCageCodeIn) {
            int _rnd = 0;
            try {
                List<GetTelebetCompSet_RollingResult> _telebetCompSetList = new List<GetTelebetCompSet_RollingResult>();
                //List<GetSysTableResult> _extNoLst = new List<GetSysTableResult>();
                int _min = 0;
                int _max = 0;
                string _minMaxStr = "";
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _telebetCompSetList = _dc.GetTelebetCompSet_Rolling(pCompNo, pCageCodeIn, "").ToList();
                    if (_telebetCompSetList.Any()) {
                        _minMaxStr = _telebetCompSetList.Select(s => s.wExtNo).FirstOrDefault() ?? "";
                        //_extNoLst = _dc.GetSysTable().Where(q => q.wItemCode.StartsWith("Telebet_ExtNoByCompNo")).ToList();
                        //string _minMaxStr = _extNoLst.Where(q => q.wValue.Substring(0, 2) == pCompNo.ToString()).FirstOrDefault().wValue;

                        string[] split = _minMaxStr.Split(new Char[] { ',' });
                        _min = Convert.ToInt32(split[0]);
                        _max = Convert.ToInt32(split[1]);
                        if (_min == 0 && _max == 0) {
                            _rnd = 0;
                        } else {
                            List<GetCustomerTelebetLogUsingExtNoResult> _logUsingExtNoList = _dc.GetCustomerTelebetLogUsingExtNo(pCompNo).ToList();

                            var range = Enumerable.Range(_min, _max).Where(i => !_logUsingExtNoList.Select(s => s.wExtNo).Contains(i.ToString()));
                            var rand = new System.Random();
                            int index = rand.Next(0, (_max - _min) - _logUsingExtNoList.Count);
                            _rnd = range.ElementAt(index);
                        }
                    }
                }
                return _rnd;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetTelebetExtNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool CallTelebet(string pApiName, long pSessionId, long pRollTranId, decimal? pRollingAmt, string pTelSms, string pCashType, long pRequestId, string pCurrCode, string pCustTelbId, string pExtNo, ref char? pIsSCGunner) {
            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();

            List<GetTelebCustListResult> _result = new List<GetTelebCustListResult>();
            decimal? _availCredit = 0;
            string _TelbSMS = "";
            string _cashType = (pCashType == "IOU") ? "N" : "R";
            string _syncURL = string.Empty;

            using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _result = _dc.GetTelebCustList("", pCustTelbId, "", 'A', DateTime.MinValue, DateTime.MaxValue, 1, 1).ToList();

                if (_result.Any()) {
                    _availCredit = _result.FirstOrDefault().wTotAmount;
                    _TelbSMS = _result.FirstOrDefault().wTelbSMS;
                }
                string _res = string.Empty;
                int _rtn = -1;
                _syncURL += string.Format("/api/Rollex/{0}", pApiName);

                _dict.Add("sessionId", pSessionId.ToString());
                _dict.Add("rollTranId", pRollTranId.ToString());
                _dict.Add("rollingAmt", pRollingAmt.ToString());
                _dict.Add("telSms", _TelbSMS);
                _dict.Add("cashType", _cashType);
                _dict.Add("currCode", pCurrCode);
                _dict.Add("rollexAvailCredit", (_availCredit ?? 0).ToString());
                _dict.Add("extNo", pExtNo);
                _dict.Add("rollexFundIORowId", pRequestId.ToString());
                _dict.Add("userId", pCustTelbId);

                try {
                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("CallTelebet_RollingInfo", _ex);
                    throw new Exception(_ex.Message);
                    //Add_ErrorLog(GetCompMainNo(), GetCompNo(), "Telebet" + pApiName, "pSessionId: " + pSessionId + ", " + "pRollTranId: " + pRollTranId + ", " +
                    //           ex.InnerException.Message + ", StackTrace:" + (ex.StackTrace));
                }

                if (!_res.StartsWith("[Err]")) {
                    ApiResponseObj _resObj = JsonConvert.DeserializeObject<ApiResponseObj>(_res);
                    _rtn = _resObj.errCd;
                    pIsSCGunner = _resObj.isSCGunner;
                } else {
                    if (!_res.Contains("Bad Request.")) {
                        AddRetrySCMRequestToApiLog("BUYCHIP", _syncURL, Utils.CreateFormattedPostRequest(_dict), pRequestId);
                    }
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, pApiName, _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pRequestId, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
                return (_rtn == 0) ? true : false;

            }
        }

        public int CallPreFundInFastSuccess(int pCompNo, string pCageCodeIn, long pSessionId, long pRollTranId, decimal? pRollingAmt, string pTelSms, string pCashType, long pRequestId, string pCurrCode, string pCustTelbId, string pExtNo, ref char? pIsSCGunner) {
            XElement _dataXML = new XElement("X", "X");
            List<GetTelebCustListResult> _result = new List<GetTelebCustListResult>();
            List<GetTelebetCompSet_RollingResult> _telebetCompSetList = new List<GetTelebetCompSet_RollingResult>();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _result = _dc.GetTelebCustList("", pCustTelbId, "", 'A', DateTime.MinValue, DateTime.MaxValue, 1, 1).ToList();
                _telebetCompSetList = _dc.GetTelebetCompSet_Rolling(pCompNo, pCageCodeIn, "").ToList();
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                }

                //var _extNoLst = _dc.GetSysTable().Where(q => q.wItemCode.StartsWith("Telebet_ExtNoByCompNo"));
                //string _minMaxStr = _extNoLst.Where(q => q.wValue.Substring(0, 2) == pCompNo.ToString()).FirstOrDefault().wValue;
                //string[] split = _minMaxStr.Split(new Char[] { ',' });
                //_zoneCd = split[1];

                _syncURL += "/api/Rollex/PreFundInFastSuccess";

                int _rtn = -1;

                try {
                    if (_result.FirstOrDefault() != null) {

                        _dict.Add("userId", _result.FirstOrDefault().wTelbCustomerID.ToString());
                        _dict.Add("userDesc", _result.FirstOrDefault().wCustCName.ToString());
                        _dict.Add("zoneCd", _zoneCd.ToString());
                        _dict.Add("CompCd", pCompNo.ToString());
                        _dict.Add("rollexTranId", pRollTranId.ToString());
                        _dict.Add("rollexSessionId", pSessionId.ToString());
                        _dict.Add("rollexFundIORowId", pRequestId.ToString());
                        _dict.Add("rollingCreditAmt", pRollingAmt.ToString());
                        _dict.Add("rollexDefaultCredit", "0");
                        _dict.Add("rollexAvailCredit", _result.FirstOrDefault().wTotAmount.ToString());
                        _dict.Add("cashType", "N");
                        _dict.Add("currCode", pCurrCode);
                        _dict.Add("extNo", pExtNo);

                        _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    }
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("CallPreFundInFastSuccess", ex);
                    //Add_ErrorLog(GetCompMainNo(), GetCompNo(), "TelebetPreFundIn", "pSessionId: " + pSessionId + ", " + "pRollTranId: " + pRollTranId + ", " +
                    //           ex.InnerException.Message + ", StackTrace:" + (ex.StackTrace));
                }
                if (!_res.StartsWith("[Err]")) {
                    ApiResponseObj _resObj = JsonConvert.DeserializeObject<ApiResponseObj>(_res);
                    if (_resObj != null) {
                        _rtn = _resObj.errCd;
                        pIsSCGunner = _resObj.isSCGunner;
                    }
                } else {
                    if (!_res.Contains("Bad Request.")) {
                        AddRetrySCMRequestToApiLog("BUYCHIPONCE", _syncURL, Utils.CreateFormattedPostRequest(_dict), pRequestId);
                    }
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "PreFundInFastSuccess", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pRequestId, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
                //WriteApiLog(99, "PreFundIn", _syncURL, CreateFormattedPostRequest(_dict), "O", "Rollex", _res, pRowID, "C");
                return _rtn;
            }
        }

        public void CallUpdateOpTelbSession(long? pSessionId, long pRequestId) {
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _res = string.Empty;
            string _syncURL = string.Empty;

            using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();

                _syncURL += "/api/Rollex/updateOperationMemberSession";
                try {
                    _dict.Add("sessionId", pSessionId.ToString());

                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("UpdateOpTelbSession", ex);
                }
                if (!_res.StartsWith("[Err]")) {
                    OpTelbApiResponseObj _resObj = JsonConvert.DeserializeObject<OpTelbApiResponseObj>(_res);
                    if (_resObj != null) {
                        _dc.SCM_OpTeleBetMonitoringSMS("BUYCHIP", pSessionId, _resObj.tableDesc, pRequestId);
                    }
                }
                int? __errorCode = 0;
                string __errMsg = "";

                _dc.WriteApiLog(99, "UpdateOpTelbSession", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pRequestId, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);

            }
        }
        //OP#25666 加多遊戲類 pEPlayType
        public SCMv2APIRespModel CallPreFundInForZone(int pCompNo, string pCageCodeIn, long pRollTranRid, long pFundInTranRid, string pTranType, decimal? pAmount, string pCurrCode, string pChipCode, string pEPlayType) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            List<GetTelebetCompSet_RollingResult> _telebetCompSetList = new List<GetTelebetCompSet_RollingResult>();
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _telebetCompSetList = _dc.GetTelebetCompSet_Rolling(pCompNo, pCageCodeIn, "").ToList();
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                }

                _syncURL += "/api/V2/Rollex/PreFundInForZone";

                try {
                    _dict.Add("zoneCd", _zoneCd);
                    _dict.Add("ZoneRollexTranId", pRollTranRid.ToString());
                    _dict.Add("RollexFundIORowId", pFundInTranRid.ToString());
                    _dict.Add("tranType", pTranType);
                    _dict.Add("currCode", pCurrCode);
                    _dict.Add("ChipCd", pChipCode);
                    _dict.Add("TranAmt", pAmount.ToString());
                    _dict.Add("NRefTranAmt", "0");

                    _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("PreFundInComplete", ex);
                }
                if (!_res.StartsWith("[Err]")) {
                    SCMv2APIRespModel _resObj = JsonConvert.DeserializeObject<SCMv2APIRespModel>(_res);
                    if (_resObj != null) {
                        _rtn = _resObj;
                    }
                } else {
                    if (!_res.Contains("Bad Request.")) {
                        AddRetrySCMRequestToApiLog("PreFundInForZone", _syncURL, Utils.CreateFormattedPostRequest(_dict), pFundInTranRid);
                    }
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "PreFundInForZone", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pFundInTranRid, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
                //WriteApiLog(99, "PreFundIn", _syncURL, CreateFormattedPostRequest(_dict), "O", "Rollex", _res, pRowID, "C");
                return _rtn;
            }
        }
        //OP#25666 加多遊戲類 pEPlayType
        public SCMv2APIRespModel CallPreFundInForZoneSCMv3(int pCompNo, string pCageCodeIn, string pSystemCd, long pPundInOutId, decimal pRegularChip, decimal pRollingChip, string pEPlayType) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            List<DataContext.SUNERP.RollingContext.GetTelebetCompSet_RollingResult> _telebetCompSetList = new List<DataContext.SUNERP.RollingContext.GetTelebetCompSet_RollingResult>();
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();
                using (DataContext.SUNERP.RollingContext.RollingDataContext _dcSun = new DataContext.SUNERP.RollingContext.RollingDataContext(SUNERPConnectionString)) {
                    _telebetCompSetList = _dcSun.GetTelebetCompSet_Rolling(pCompNo, pCageCodeIn, "").ToList();
                }
                //_telebetCompSetList = _dc.GetTelebetCompSet_Rolling(pCompNo, pCageCodeIn, "").ToList();
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.ZoneCD).FirstOrDefault() ?? "";
                }

                //_syncURL += "/api/v3/admin/propZoneWallet/fundIn";
                bool rp = false;
                FundInRt _rt = null;
                try {
                    _rt = new FundInRt() { systemCd = pSystemCd, zoneCd = _zoneCd, fundInOutId = pPundInOutId, regularChip = pRegularChip, rollingChip = pRollingChip };
                    rp = Utils.CallApi(_syncURL, "/api/v3/admin/propZoneWallet/fundIn", _rt);
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("CallPreFundInForZoneSCMv3", ex);
                }
                if (rp) {
                    _rtn.errCd = 0;
                }

                int? __errorCode = 0;
                string __errMsg = "";
                try {
                    _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_rt));
                } catch {

                }
                _dc.WriteApiLog(99, "CallPreFundInForZoneSCMv3", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pPundInOutId, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
                return _rtn;
            }
        }



        public List<GetCustomerTelbRollingResult> GetTbRolling(GetRollTranTBListRt pRt, ref int? pCode, ref string pMsg) {
            try {
                List<GetCustomerTelbRollingResult> _rtnList = new List<GetCustomerTelbRollingResult>();
                List<GetCustomerTelbRollingResult> _tmpList = new List<GetCustomerTelbRollingResult>();
                List<GetTelebetCompSet_RollingResult> _telebetCompSetList = new List<GetTelebetCompSet_RollingResult>();
                SCMv2APIRespModel _apiResp = new SCMv2APIRespModel();
                Dictionary<string, string> _dict = new Dictionary<string, string>();
                string _res = string.Empty;
                string _syncURL = string.Empty;
                string _zoneCd = string.Empty;

                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/api/V2/Rollex/GetMemberSessionList";

                    _telebetCompSetList = _dc.GetTelebetCompSet_Rolling(pRt.pCompNo, pRt.bCageCodeIn, "").ToList();

                    if (_telebetCompSetList.Any() && pRt.pCompNo != 0) {
                        _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                    }

                    try {
                        _dict.Add("zoneCd", _zoneCd);
                        _dict.Add("agentInternalRID", pRt.pAgentCodeIn);
                        _dict.Add("pageNo", "1");
                        _dict.Add("pageSize", "9999");


                        _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    } catch (Exception ex) {
                        AcsUtils.WriteEvtLog("GetMemberSessionList", ex);
                    }

                    if (!_res.StartsWith("[Err]")) {
                        SCMv2APIRespModel.SCMv2GetRollingModelList _resRollingLst = JsonConvert.DeserializeObject<SCMv2APIRespModel.SCMv2GetRollingModelList>(_res);
                        if (_resRollingLst != null) {
                            _tmpList = _dc.GetCustomerTelbRolling(pRt.pAgentCodeIn, pRt.pCust_TB, pRt.pCompNo, pRt.bCageCodeIn).ToList();

                            var _rtn = (from Item1 in _tmpList
                                        join Item2 in _resRollingLst._rollLst
                                        on Item1.wAgentCodeIn equals Item2.agentInternalRID
                                        where
                                             Item1.wCustRowID == long.Parse(Item2.memberInternalRID)
                                        select new GetCustomerTelbRollingResult {
                                            wAgentCodeIn = Item1.wAgentCodeIn,
                                            wAgentCode_Display = Item1.wAgentCode_Display,
                                            wCustRowID = Item1.wCustRowID,
                                            wCustCName = Item1.wCustCName,
                                            wTelbCustomerID = Item1.wTelbCustomerID,
                                            wTelbCustomerNumID = Item1.wTelbCustomerNumID,
                                            wZoneCD = Item2.zoneCD,
                                            wChipCode = Item2.chipCD,
                                            wCurrCode = Item2.currCode,
                                            wRolling = Item2.totNRefPur ?? 0
                                        }).ToList();

                            _rtnList = _rtn.ToList();

                            _rtnList.Join(_telebetCompSetList, (TelbR) => TelbR.wZoneCD, (TelbComp) => TelbComp.wZoneCD, (TelbR, TelbComp) => {
                                TelbR.wZoneCageCodeIn = TelbComp.wCageCodeIn;
                                return TelbR;
                            }).ToList();
                        }
                    }

                    pMsg = "OK";

                    return _rtnList;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerTelbRolling", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void AddRetrySCMRequestToApiLog(string pBuyChipType, string pURL, string pPostData, long pRequestRid) {
            string _retryURL = "";
            using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                _retryURL = _dc.GetSysTable().Where(w => w.wItemCode == "SMS_TELB_PROVIDER_URL").Select(s => s.wValue).FirstOrDefault();

                Dictionary<string, string> _dictInt = new Dictionary<string, string>();

                // Internal SMS
                _dictInt.Add("systemId", "ACSRollex");
                _dictInt.Add("licenseKey", "4f59dbc7-f478-46a7-8090-cecd80532b0a");
                _dictInt.Add("apiName", "UpdateTelebetDataForRetry");
                _dictInt.Add("buyChipType", pBuyChipType);
                _dictInt.Add("buyChipURL", pURL);
                _dictInt.Add("buyChipPostData", pPostData);
                _dictInt.Add("buyChipRequestRid", pRequestRid.ToString());

                string populatedEndPoint = Utils.CreateFormattedPostRequest(_dictInt);

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(33, "sms_TelbRequest", _retryURL, populatedEndPoint.ToString(), "O", "RollsMary", "", 0, pRequestRid, "O", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
            }

        }

        public List<GetMCustomerTelbLogBySessionIDResult> GetMCustomerTelbLogBySessionID(GetMCustomerTelbLogBySessionIDRt pRt, ref string pMsg) {
            List<GetMCustomerTelbLogBySessionIDResult> _rtnList = null;

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMCustomerTelbLogBySessionID(pRt.pSessionID, pRt.pRollTranRid).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerTelebetLog_RollingResult> GetCustomerTelebetLog_Rolling(GetCustomerTelebetLog_RollingRt pRt, ref string pMsg) {
            List<GetCustomerTelebetLog_RollingResult> _rtnList = null;

            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerTelebetLog_Rolling(pRt.pRowID, pRt.pCustomerID, pRt.pOperateType, pRt.pRollTranID, pRt.pSessionID, pRt.pType, pRt.pRequestStatus).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetProcessCustExternalRollResult> SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt, ref int? pErrCode, ref string pMsg, ref long? pCustomerRid, ref long? pCustExternalRollRid) {
            List<SetProcessCustExternalRollResult> _rtnList = new List<SetProcessCustExternalRollResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetProcessCustExternalRollModel>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.SetProcessCustExternalRoll(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref pCustomerRid, ref pCustExternalRollRid).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessCustExternalRoll", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private bool IsOperateNewDbFlow() {
            using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                if (_dc.GetSysTable_ByItemCode_Rolling(ConstantString.KEY_IS_OPERATE_NEW_DB_FLOW).Select(s => s.wValue).FirstOrDefault() == "Y") {
                    return true;
                }
            }
            return false;
        }

        private string CreateFormattedPostRequest(ICollection<KeyValuePair<string, string>> values) {
            var paramterBuilder = new StringBuilder();
            var counter = 0;
            foreach (var value in values) {
                paramterBuilder.AppendFormat("{0}={1}", value.Key, HttpUtility.UrlEncode(value.Value, Encoding.UTF8));

                if (counter != values.Count - 1) {
                    paramterBuilder.Append("&");
                }

                counter++;
            }

            return paramterBuilder.ToString();
        }


        private void CallApi_ERollTranRecordInsertXML(ERollTranRecordInsertXMLRt pRt, long? pRollTranDtlRID, int? pNewTran, string wQueryStr) {
            int? __errorCode = 0;
            string __errMsg = "";
            string pVwRollTranDtlXML = Transform.ToXML<GetRollTranDtlByTranNoResult>(pRt.pData).InnerXml;
            Dictionary<string, string> _parameters = new Dictionary<string, string>();
            _parameters.Add("spName", "ERollTranRecordInsertXML");
            _parameters.Add("pVwRollTranDtlXML", pVwRollTranDtlXML);
            _parameters.Add("pTranNo", pRt.pData[0].wTranNo);
            _parameters.Add("pRefNoOperate", pRt.pData[0].wRefNoOperate);
            _parameters.Add("pRollTranDtlRID", pRollTranDtlRID.ToString());
            _parameters.Add("pNewTran", pNewTran.ToString());
            _parameters.Add("pRowCompNo", pRt.pCompNo.ToString());
            var populatedEndPoint = CreateFormattedPostRequest(_parameters);
            using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                //_dc.WriteApiLog(pRt.bMainCompNo, "RollsMary_to_OP_ERollTranRecordInsertXML", wQueryStr, populatedEndPoint, "O", "OperateDb", String.Empty, 0, pRt.pData[0].RowID, "O", null, string.Empty, ref __errorCode, ref __errMsg);
                _dc.WriteSysRetryProcess(pRt.bMainCompNo, "RollsMary_to_OP_ERollTranRecordInsertXML", null, pRt.pData[0].wTranNo, pRt.pData[0].wRefNoOperate, wQueryStr, populatedEndPoint, String.Empty, 0, 'O', ref __errorCode, ref __errMsg);

            }
        }

        private void CallApi_SetRollingTranDtl(SetRollingTranDtlRt pRt, int? pNewTran, long? pRollTranDtlRID, string wQueryStr) {
            if (pRt.pData != null && pRt.pData.Count > 0) {
                int? __errorCode = 0;
                string __errMsg = "";
                string pVwRollTranDtlXML = Transform.ToXML<GetRollTranDtl_ByRowIDResult>(pRt.pData).InnerXml;

                Dictionary<string, string> _parameters = new Dictionary<string, string>();
                //_parameters = pRt.pData[0].CastDicionaryWithPropertyNames<GetRollTranDtl_ByRowIDResult>();
                _parameters.Add("spName", "ERollTranRecordInsertXML");
                _parameters.Add("pVwRollTranDtlXML", pVwRollTranDtlXML);
                _parameters.Add("pTranNo", pRt.pData[0].wTranNo);
                _parameters.Add("pRefNoOperate", pRt.pData[0].wRefNoOperate);
                _parameters.Add("pRollTranDtlRID", pRollTranDtlRID.ToString());
                _parameters.Add("pNewTran", pNewTran.ToString());
                _parameters.Add("pRowCompNo", pRt.bMainCompNo.ToString());
                var populatedEndPoint = CreateFormattedPostRequest(_parameters);
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    //_dc.WriteApiLog(pRt.bMainCompNo, "RollsMary_to_OP_SetRollingTranDtl", wQueryStr, populatedEndPoint, "O", "OperateDb", String.Empty, 0, pRt.pData[0].RowID, "O", null, string.Empty, ref __errorCode, ref __errMsg);
                    _dc.WriteSysRetryProcess(pRt.bMainCompNo, "RollsMary_to_OP_SetRollingTranDtl", null, pRt.pData[0].wTranNo, pRt.pData[0].wRefNoOperate, wQueryStr, populatedEndPoint, String.Empty, 0, 'O', ref __errorCode, ref __errMsg);
                }
            }

        }

        private void CallApi_BindingOperateRefNo(string pSpName, string pRollTranNo, long pRollTranDtlRID, string pRefNoOperate, int pCompNo, long pUpdBy, ref int? pErrCode, ref string pMsg) {
            try {
                WS_OPDB.OperateDbSoapClient _opDbS = new WS_OPDB.OperateDbSoapClient();
                string _QueryStr = _opDbS.Endpoint.ListenUri.ToString();

                Dictionary<string, string> _parameters = new Dictionary<string, string>();
                _parameters.Add("pSpName", pSpName);
                _parameters.Add("pRollTranNo", pRollTranNo);
                _parameters.Add("pRollTranDtlRID", pRollTranDtlRID.ToString());
                _parameters.Add("pRefNoOperate", pRefNoOperate);
                _parameters.Add("pUpdBy", pUpdBy.ToString());
                var populatedEndPoint = CreateFormattedPostRequest(_parameters);
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.WriteSysRetryProcess(pCompNo, "RollsMary_to_OP_BindingOperateRefNo", null, pRollTranNo, pRefNoOperate, _QueryStr, populatedEndPoint, String.Empty, 0, 'O', ref pErrCode, ref pMsg);
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CallApi_BindingOperateRefNo", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult> OPDB_GetValue_eRollTranRecordInsertXML(WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLRt pRt, ref string pQueryStr, ref string pMsg) {
            var _rtnList = new List<WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>();
            WS_OPDB.OperateDbSoapClient _opDbS = new WS_OPDB.OperateDbSoapClient();
            try {
                _rtnList = _opDbS.OPDB_GetValue_eRollTranRecordInsertXML(pRt, ref pMsg).ToList();
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pQueryStr = _opDbS.Endpoint.ListenUri.ToString();
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OperateRollsMaryNetwork", _ex);
                throw new Exception(_ex.Message);
                // return null;
            }
        }


        public List<SetCounterRollingCheckOutResult> SetCounterRollingCheckOut(SetCounterRollingCheckOutRt pRt, ref string pGUID, ref int? pErrCode, ref string pMsg) {
            List<SetCounterRollingCheckOutResult> _rtnList = new List<SetCounterRollingCheckOutResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    XElement pRollingXML = null;
                    string _pXMLStr = Transform.ToXML<CounterRollingCheckOutModel>(pRt.pRollingXML).InnerXml;
                    pRollingXML = XElement.Parse(_pXMLStr);


                    XElement pTransferXML = null;
                    if (pRt.pIsTransfer == 'Y') {
                        string _pTransferXMLStr = AcsUtils.TransferCentre_ToXML(pRt.pTransferXML).InnerXml;
                        pTransferXML = XElement.Parse(_pTransferXMLStr);
                    }

                    _rtnList = _dc.SetCounterRollingCheckOut(pRt.bMainCompNo, pRollingXML, pTransferXML, pRt.bNonceToken, pRt.pTryRun, ref pGUID, pRt.pIsTransfer, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCounterRollingCheckOut", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetAgentFollowForMDClientResult> SetAgentFollowForMDClient(SetAgentFollowForMDClientRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetAgentFollowForMDClientResult> _rtnList = new List<SetAgentFollowForMDClientResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.SetAgentFollowForMDClient(pRt.pAgentCodeIn, pRt.bMainCompNo, pRt.pUpdBy, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentFollowForMDClient", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetQuickTranRequestWithLoginUsr(SetQuickTranRequestWithLoginUsrRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                SetQuickTranRequestResult _rtn = new SetQuickTranRequestResult();
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetQuickTranRequestByStaffResult> _getQuickTranRequestByStaff = new List<GetQuickTranRequestByStaffResult>();
                    List<GetLoginUserByCompNoResult> _loginUsrLst = _dc.GetLoginUserByCompNo(pRt.pCompNo).ToList();

                    List<GetLoginUserByCompNoResult> _usrRIDLst = new List<GetLoginUserByCompNoResult>();
                    if (_loginUsrLst != null && _loginUsrLst.Count > 0) {

                        foreach (var item in _loginUsrLst.Where(x => String.IsNullOrEmpty(pRt.pDeviceUID) || x.wDeviceUID != pRt.pDeviceUID)) {
                            _usrRIDLst.Add(item);
                        }
                        if (_usrRIDLst != null && _usrRIDLst.Count() > 0) {

                            _usrRIDLst.ForEach(r => _getQuickTranRequestByStaff.Add(new GetQuickTranRequestByStaffResult() {
                                RowID = 0,
                                wCustWinLossTranRID = -1,
                                wFromFollowBy = -1,
                                wFromTableCodeIn = "",
                                wFromSeatID = -1,
                                wToFollowBy = r.wUserRID ?? 0,
                                wToTableCodeIn = "",
                                wToSeatID = -1,
                                wAction = "REQUEST",
                                wCompNo = r.wCompNo ?? 0,
                                wFromDeviceUID = pRt.pDeviceUID ?? "",
                                wToDeviceUID = r.wDeviceUID
                            }));

                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML<GetQuickTranRequestByStaffResult>(_getQuickTranRequestByStaff).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtn = _dc.SetQuickTranRequest(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault();

                        }
                    }

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                    _rtnRowID = _rtn.RowID;
                }
                return _rtnRowID ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentExtByAgentCodeIn_RollingResult> GetAgentExtByAgentCodeIn(GetAgentExtByAgentCodeInRt pRt, ref string pMsg) {
            List<GetAgentExtByAgentCodeIn_RollingResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentExtByAgentCodeIn_Rolling(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void UpdateAgentNation(NationModel pModel, int pMainCompNo, ref string pAgentMsg) {
            List<NationModel> _list = new List<NationModel>();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                    _list.Add(pModel);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<NationModel>(_list).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentNation(pMainCompNo, pXML, "", ref _ErrCode, ref _msg);

                    if (_msg != "" || _msg != "OK")
                        pAgentMsg = _msg;

                }
            } catch (Exception _ex) {

                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSIntroduceFollowStaffTemplateTypeResult> GetSMSIntroduceFollowStaffTemplateType(GetSMSIntroduceFollowStaffTemplateTypeRt pRt, ref string pMsg) {
            List<GetSMSIntroduceFollowStaffTemplateTypeResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSIntroduceFollowStaffTemplateType(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSIntroduceFollowStaffTemplateType", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetBPlayTranDtlResult> GetBPlayTranDtl(GetBPlayTranDtlRt pRt, ref string pMsg) {
            List<GetBPlayTranDtlResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {

                    _rtnList = _dc.GetBPlayTranDtl(
                        pRt.pRowID,
                        pRt.pAgentCodeIn,
                        pRt.pBPlayTranRefNo,
                        pRt.pStartDate,
                        pRt.pEndDate,
                        pRt.pSettleDate,
                        pRt.pStatusBPlay,
                        pRt.pGameSite,
                        pRt.pRollTranYearMth,
                        pRt.pLineGrp,
                        pRt.pCageCodeIn,
                        pRt.bPageSize,
                        pRt.bPageNum
                        ).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCounterBalV3_RollingAmtResult> GetCounterBalV3_RollingAmt(GetCounterBalV3_RollingAmtRt pRt, ref string pMsg) {
            List<GetCounterBalV3_RollingAmtResult> _rtnList = new List<GetCounterBalV3_RollingAmtResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterBalV3_RollingAmt(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pLineGrp, pRt.pShowType, pRt.pCounterChipCode, pRt.pRangeType).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterBalV3_RollingAmt", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetAgentIsCreateQualifiedResult GetAgentIsCreateQualified(GetAgentIsCreateQualifiedRt pRt, ref string pMsg) {
            GetAgentIsCreateQualifiedResult _rtn = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement _pCashChipXML = null;
                    if (pRt.pCashChipXML != null) {
                        string _pXMLStr = Transform.ToXML<GetAgentIsCreateQualifiedCashChipModel>(pRt.pCashChipXML).InnerXml;
                        _pCashChipXML = XElement.Parse(_pXMLStr);
                    }

                    _rtn = _dc.GetAgentIsCreateQualified(pRt.pAgentCodeIn, pRt.pCheckType, _pCashChipXML).FirstOrDefault();
                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentIsCreateQualified", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetRollingCenterLstResult> GetRollingCenterLst(GetRollingCenterLstRt pRt, ref string pMsg) {
            List<GetRollingCenterLstResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingCenterLst(pRt.pAgentCodeIn, pRt.pLocation, pRt.pCompNo, pRt.pStartDate, pRt.pEndDate, pRt.pRefNo, pRt.pStatus, pRt.pShowOutStanding, pRt.pPageSize, pRt.pPageNum, pRt.pCurrCode, pRt.pRefTranNo, pRt.pCustomerRID, pRt.pDepositor, pRt.bSort).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingCenterLst", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetRollingCenterDetailsLstResult> GetRollingCenterDetailsLst(GetRollingCenterDetailsLstRt pRt, ref string pMsg) {
            List<GetRollingCenterDetailsLstResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<RollingCentreGuidModel>(pRt.pGuidBatch).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingCenterDetailsLst(pXML).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingCenterLst", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetRollingCenterSourceHistoryResult> GetRollingCenterSourceHistory(GetRollingCenterSourceHistoryRt pRt, ref string pMsg) {
            List<GetRollingCenterSourceHistoryResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingCenterSourceHistory(pRt.pBatchGuid).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingCenterSourceHistory", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetRollingCenterSourceHistory_RollingCardResult> GetRollingCenterSourceHistory_RollingCard(GetRollingCenterSourceHistoryRt pRt, ref string pMsg) {
            List<GetRollingCenterSourceHistory_RollingCardResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingCenterSourceHistory_RollingCard(pRt.pBatchGuid, pRt.pWithCheckout).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingCenterSourceHistory_RollingCard", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetRollingCentreAgentIOUResult> GetRollingCentreAgentIOU(GetRollingCentreAgentIOURt pRt, ref string pMsg) {
            List<GetRollingCentreAgentIOUResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingCentreAgentIOU(pRt.pAgentCodeIn, pRt.pRateType, pRt.pCurrCode).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingCentreAgentIOU", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetRollingCentreInfoResult> GetRollingCentreInfo(GetRollingCentreInfoRt pRt, ref string pMsg) {
            List<GetRollingCentreInfoResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingCentreInfo(pRt.pBatchGuid).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingCentreInfo", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetRollingBatchGuidByTranNoResult> GetRollingBatchGuidByTranNo(GetRollingBatchGuidByTranNoRt pRt, ref string pMsg) {
            List<GetRollingBatchGuidByTranNoResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingBatchGuidByTranNo(pRt.pTranNo, pRt.pType).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingBatchGuidByTranNo", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<SetRollingCentreChipIResult> SetRollingCentreChipI(SetRollingCentreChipIRt pRt, ref string pGUID, ref int? pErrCode, ref string pMsg) {
            List<SetRollingCentreChipIResult> _rtnList = new List<SetRollingCentreChipIResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    XElement pRollingXML = null;
                    string _pXMLStr = Transform.ToXML<RollingCentreChipIModel>(pRt.pRollingXML).InnerXml;
                    pRollingXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetRollingCentreChipI(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRollingXML, pRt.bNonceToken, pRt.pTryRun, ref pGUID, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRollingCentreChipI", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollingCenterSourceHistoryICR_RollingCardResult> GetRollingCenterSourceHistoryICR_RollingCard(GetRollingCenterSourceHistoryICR_RollingCardRt pRt, ref string pMsg) {
            List<GetRollingCenterSourceHistoryICR_RollingCardResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingCenterSourceHistoryICR_RollingCard(pRt.pBatchGuid, pRt.pRefNo, pRt.pSourceType).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingCenterSourceHistoryICR_RollingCard", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<SetRollingCentreChipI_WithdrawResult> SetRollingCentreChipI_Withdraw(SetRollingCentreChipI_WithdrawRt pRt, ref string pGUID, ref int? pErrCode, ref string pMsg) {
            List<SetRollingCentreChipI_WithdrawResult> _rtnList = new List<SetRollingCentreChipI_WithdrawResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    XElement pRollingXML = null;
                    string _pXMLStr = Transform.ToXML<RollingCentreChipIModel>(pRt.pRollingXML).InnerXml;
                    pRollingXML = XElement.Parse(_pXMLStr);

                    XElement pRollingDtlXML = null;
                    string _pXMLDtlStr = Transform.ToXML<RollingCentreChipIDtlModel>(pRt.pRollingDtlXML).InnerXml;
                    pRollingDtlXML = XElement.Parse(_pXMLDtlStr);

                    XElement pPitRequest = null;
                    List<PitRequestModel> _pitRequest = new List<PitRequestModel>();
                    _pitRequest.Add(new PitRequestModel() {
                        RowID = pRt.pPitTranRequestRefRID,
                        PitTranRequestRID = pRt.pPitTranRequestRID
                    });

                    if (_pitRequest != null) {
                        string _pPitXMLStr = Transform.ToXML<PitRequestModel>(_pitRequest).InnerXml;
                        pPitRequest = XElement.Parse(_pPitXMLStr);
                    }

                    _rtnList = _dc.SetRollingCentreChipI_Withdraw(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRollingXML, pRollingDtlXML, pPitRequest, pRt.bNonceToken, pRt.pTryRun, ref pGUID, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRollingCentreChipI_Withdraw", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetIOUOutstandingByAgentResult> GetIOUOutstandingByAgent(GetIOUOutstandingByAgentRt pRt, ref string pMsg) {
            List<GetIOUOutstandingByAgentResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _rtnList = _dc.GetIOUOutstandingByAgent(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pLocationGrp, pRt.pLineGrp, pRt.pCurrCode, pRt.pShowSubsidiary).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetRollingCentreExchangeResult> SetRollingCentreExchange(SetRollingCentreExchangeRt pRt, ref XElement pTransferXml, ref string pGUID, ref int? pErrCode, ref string pMsg) {
            List<SetRollingCentreExchangeResult> _rtnList = new List<SetRollingCentreExchangeResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    XElement pRollingXML = null;
                    string _pXMLStr = Transform.ToXML<RollingCentreExchangeModel>(pRt.pRollingXML).InnerXml;
                    pRollingXML = XElement.Parse(_pXMLStr);

                    XElement pRollingDtlXML = null;
                    string _pXMLDtlStr = Transform.ToXML<RollingCentreExchange_TransferModel>(pRt.pTransferXML).InnerXml;
                    pRollingDtlXML = XElement.Parse(_pXMLDtlStr);

                    XElement pTransferResultXml = null;

                    _rtnList = _dc.SetRollingCentreExchange(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRollingXML, pRollingDtlXML, ref pTransferXml, ref pTransferResultXml, pRt.bNonceToken, pRt.pTryRun, 'Y', ref pGUID, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRollingCentreExchange", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetRollingCentreExchangeV2Result> SetRollingCentreExchangeV2(SetRollingCentreExchangeV2Rt pRt, ref XElement pTransferXml, ref string pGUID, ref int? pErrCode, ref string pMsg) {
            List<SetRollingCentreExchangeV2Result> _rtnList = new List<SetRollingCentreExchangeV2Result>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pRollingXML = null;
                    string _pXMLStr = Transform.ToXML<RollingCentreExchangeModel>(pRt.pRollingXML).InnerXml;
                    pRollingXML = XElement.Parse(_pXMLStr);

                    XElement pRollingTransferXML = null;
                    string _pXMLTransferStr = Transform.ToXML<RollingCentreExchange_TransferModel>(pRt.pTransferXML).InnerXml;
                    pRollingTransferXML = XElement.Parse(_pXMLTransferStr);

                    XElement pTransferResultXml = null;

                    _rtnList = _dc.SetRollingCentreExchangeV2(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRollingXML, pRollingTransferXML, ref pTransferXml, ref pTransferResultXml, pRt.bNonceToken, pRt.pTryRun, 'Y', ref pGUID, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRollingCentreExchange", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCardCodeV2Result> GetCardCodeV2(GetCardCodeV2Rt pRt, ref string pMsg) {
            List<GetCardCodeV2Result> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    XElement pCardCodeXML = null;
                    string _pXMLStr = Transform.ToXML<RollingCardCodeModel>(pRt.pCardCodeXML).InnerXml;
                    pCardCodeXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.GetCardCodeV2(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pType, pRt.pRefNo, pCardCodeXML).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCardCodeV2", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCounterRollingPrincipalDtlForRollingCentreResult> GetCounterRollingPrincipalDtlForRollingCentre(GetCounterRollingPrincipalDtlForRollingCentreRt pRt, ref string pMsg) {
            List<GetCounterRollingPrincipalDtlForRollingCentreResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterRollingPrincipalDtlForRollingCentre(pRt.pBatchGuid, pRt.pTranNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPitRequestListResult> GetPitRequestList(GetPitRequestListRt pRt, ref string pMsg) {
            List<GetPitRequestListResult> _rtnList = null;
            try {
                using (Rolling_SUNERPDataContext _dc = new Rolling_SUNERPDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetPitRequestList(pRt.pCompNo, pRt.pCageCodeIn, pRt.pAgentCodeIn, pRt.pTicketNumber, pRt.pStartDT, pRt.pEndDT, pRt.pRecStatus, pRt.pReferNo, pRt.pSourceType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPitRequestListCountResult> GetPitRequestListCount(GetPitRequestListCountRt pRt, ref string pMsg) {
            List<GetPitRequestListCountResult> _rtnList = null;
            try {
                using (Rolling_SUNERPDataContext _dc = new Rolling_SUNERPDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetPitRequestListCount(pRt.pCompNo, pRt.pCageCodeIn, pRt.pAgentCodeIn, pRt.pTicketNumber, pRt.pStartDT, pRt.pEndDT, pRt.pRecStatus, pRt.pReferNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPitRequestTransferAllTranResult> GetPitRequestTransferAllTran(GetPitRequestTransferAllTranRt pRt, ref string pMsg) {
            List<GetPitRequestTransferAllTranResult> _rtnList = null;
            try {
                using (Rolling_SUNERPDataContext _dc = new Rolling_SUNERPDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetPitRequestTransferAllTran(pRt.pPitTranRequestRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetPitRequestCageAction(SetPitRequestCageActionRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (Rolling_SUNERPDataContext _dc = new Rolling_SUNERPDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pFollowUpTogetherRID = null;
                    if (pRt.pFollowUpTogetherRidXML != null) {
                        string _pXMLStr = Transform.ToXML<SetPitRequestCageActionResult>(pRt.pFollowUpTogetherRidXML).InnerXml;
                        pFollowUpTogetherRID = XElement.Parse(_pXMLStr);
                    }

                    _dc.SetPitRequestCageAction(pRt.pCompNo, pRt.pRequestRID, pFollowUpTogetherRID, pRt.pResponseRemark, pRt.pAction, pRt.pSettleUUID, pRt.pUpdBy, pRt.IsRemark, 0, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetPitRequestCageIVR(SetPitRequestCageIVRRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (Rolling_SUNERPDataContext _dc = new Rolling_SUNERPDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetPitRequestCageIVR(pRt.pCompNo, pRt.pRequestRID, pRt.pIVR, pRt.pSettleUUID, pRt.pUpdBy, 0, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetRollingCentreRtnLastMthRollingResult> SetRollingCentreRtnLastMthRolling(SetRollingCentreRtnLastMthRollingRt pRt, ref string pGUID, ref int? pErrCode, ref string pMsg) {
            List<SetRollingCentreRtnLastMthRollingResult> _rtnList = new List<SetRollingCentreRtnLastMthRollingResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    XElement pRollingXML = null;
                    string _pXMLStr = Transform.ToXML<RollingCentreChipIModel>(pRt.pRollingXML).InnerXml;
                    pRollingXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetRollingCentreRtnLastMthRolling(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRollingXML, pRt.bNonceToken, pRt.pTryRun, ref pGUID, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRollingCentreRtnLastMthRolling", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollingCentreExchangeLogResult> GetRollingCentreExchangeLog(GetRollingCentreExchangeLogRt pRt, ref string pMsg) {
            List<GetRollingCentreExchangeLogResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRollingCentreExchangeLog(pRt.pGuid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollingCentreExchangeCurrResult> GetRollingCentreExchangeCurr(GetRollingCentreInfoRt pRt, ref string pMsg) {
            List<GetRollingCentreExchangeCurrResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRollingCentreExchangeCurr(pRt.pBatchGuid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetRollingCentreRtnCurrResult> SetRollingCentreRtnCurr(SetRollingCentreRtnCurrRt pRt, ref string pGUID, ref int? pErrCode, ref string pMsg) {
            List<SetRollingCentreRtnCurrResult> _rtnList = new List<SetRollingCentreRtnCurrResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    XElement pTransferXML = null;
                    string _pXMLDtlStr = Transform.ToXML<RollingCentreRtnCurr_TransferModel>(pRt.pTransferXML).InnerXml;
                    pTransferXML = XElement.Parse(_pXMLDtlStr);

                    _rtnList = _dc.SetRollingCentreRtnCurr(pRt.pBatchGuid, pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pTransferXML, pRt.bNonceToken, pRt.pTryRun, pRt.pUpdBy, pRt.pAuthBy, ref pGUID, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRollingCentreRtnCurr", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPitRequestDtlResult> GetPitRequestDtl(GetPitRequestDtlRt pRt, ref string pMsg) {
            List<GetPitRequestDtlResult> _rtnList = null;
            try {
                using (Rolling_SUNERPDataContext _dc = new Rolling_SUNERPDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetPitRequestDtl(pRt.pPitTranRequestRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollingCentreSpecialRatioCheckResult> GetRollingCentreSpecialRatioCheck(GetRollingCentreSpecialRatioCheckRt pRt, ref string pMsg) {
            List<GetRollingCentreSpecialRatioCheckResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRollingCentreSpecialRatioCheck(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollingCentreRatioResult> GetRollingCentreRatio(GetRollingCentreInfoRt pRt, ref string pMsg) {
            List<GetRollingCentreRatioResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRollingCentreRatio(pRt.pBatchGuid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollingCentreInOutResult> GetRollingCentreInOut(GetRollingCentreInOutRt pRt, ref string pMsg) {
            List<GetRollingCentreInOutResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRollingCentreInOut(pRt.pBatchGuid, pRt.pTranNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetRollingCentreInOutResult> SetRollingCentreInOut(SetRollingCentreInOutRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetRollingCentreInOutResult> _rtnList = new List<SetRollingCentreInOutResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetRollingCentreInOutResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetRollingCentreInOut(pXML, pRt.bMainCompNo, 0, "", 'Y', ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRollingCentreInOut", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetRollingCentreResumeResult> SetRollingCentreResume(SetRollingCentreResumeRt pRt, ref string pGUID, ref int? pErrCode, ref string pMsg) {
            List<SetRollingCentreResumeResult> _rtnList = new List<SetRollingCentreResumeResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.SetRollingCentreResume(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter
                        , pRt.pCompNo, pRt.pCageCodeIn, pRt.pCounter
                        , pRt.pBatchGuid, pRt.pTranNo, pRt.pUpdBy, "", ref pGUID, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRollingCentreResume", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollingCentrePreCheckOutResult> GetRollingCentrePreCheckOut(GetRollingCentrePreCheckOutRt pRt, ref string pMsg) {
            List<GetRollingCentrePreCheckOutResult> _rtnList = null;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRollingCentrePreCheckOut(pRt.pBatchGuid, pRt.pTranNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranDtl_ByGuidResult> GetRollTranDtl_ByGuid(GetRollTranDtl_ByGuidRt pRt, ref string pMsg) {
            List<GetRollTranDtl_ByGuidResult> _rtnList = new List<GetRollTranDtl_ByGuidResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranDtl_ByGuid(pRt.pGuid).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollTranDtl_ByGuid", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetRollingSummaryByTranNoResult GetRollingSummaryByTranNo(GetRollingSummaryByTranNoRt pRt, ref string pMsg) {
            GetRollingSummaryByTranNoResult _rtnList = new GetRollingSummaryByTranNoResult();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingSummaryByTranNo(pRt.pTranNo, pRt.pBatchGuid).FirstOrDefault();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingSummaryByTranNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetRollingCentrePokerResult> SetRollingCentrePoker(SetRollingCentrePokerRt pRt, ref string pGUID, ref int? pErrCode, ref string pMsg) {
            List<SetRollingCentrePokerResult> _rtnList = new List<SetRollingCentrePokerResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    XElement pRollingXML = null;
                    string _pXMLStr = Transform.ToXML<RollingCentrePokerModel>(pRt.pRollingXML).InnerXml;
                    pRollingXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetRollingCentrePoker(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRollingXML, pRt.bNonceToken, pRt.pTryRun, ref pGUID, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRollingCentreChipI", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollingCentreAgentRelateLogResult> GetRollingCentreAgentRelateLog(GetRollingCentreAgentRelateLogRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetRollingCentreAgentRelateLogResult> _rtn = new List<GetRollingCentreAgentRelateLogResult>();
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetRollingCentreAgentRelateLog(pRt.pBatchGuid).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingCentreAgentRelateLog", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public int SetRollingCentreAgentRelateLog(SetRollingCentreAgentRelateLogRt pRt, ref int? pErrCode, ref string pMsg) {
            int _rtn = 0;
            try {
                using (RollingDataContext _dc = new RollingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetRollingCentreAgentRelateLogResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtn = _dc.SetRollingCentreAgentRelateLog(pXML, pRt.bMainCompNo, 0, "", ref pErrCode, ref pMsg);
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRollingCentreAgentRelateLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region sunerp

        public List<DataContext.SUNERP.RollingContext.GetAgentOverdueMarkerSummaryByAgentCodeInResult> GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.RollingContext.GetAgentOverdueMarkerSummaryByAgentCodeInResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.RollingContext.RollingDataContext _dc = new DataContext.SUNERP.RollingContext.RollingDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetAgentOverdueMarkerSummaryByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentOverdueMarkerSummaryByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.RollingContext.GetAgentProfileConditionSetByAgentCodeInResult> GetAgentProfileConditionSetByAgentCodeIn(GetAgentProfileConditionSetByAgentCodeInRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.RollingContext.GetAgentProfileConditionSetByAgentCodeInResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.RollingContext.RollingDataContext _dc = new DataContext.SUNERP.RollingContext.RollingDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetAgentProfileConditionSetByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentProfileConditionSetByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetTelebetPropsChipTranByRowId(SetTelebetPropsChipTranByRowIdRt pRt, ref int? pErrCode, ref string pMsg) {
            string _apiMsg = string.Empty;
            bool _apiSuccess = false;
            string _SCMEndPoint = string.Empty;
            decimal _availCredit = 0;

            try {
                using (DataContext.SUNERP.RollingContext.RollingDataContext _dcSUNERP = new DataContext.SUNERP.RollingContext.RollingDataContext(SUNERPConnectionString)) {
                    _dcSUNERP.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //改為直接call sp

                    _dcSUNERP.SetTelebetPropChipByRowId(
                        pRt.pRowID
                        , pRt.pUuidChipB
                        , pRt.pUuidRolling
                        , pRt.pIsUuidChipB
                        , pRt.pIsUuidRolling
                        , pRt.pUpdBy
                        , 0
                        , ref pErrCode
                        , ref pMsg);
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    if (_apiSuccess) {
                        pMsg = "OK";
                    } else {
                        pMsg = _apiMsg;
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTelebetPropsChipTranByRowId_Rolling", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.RollingContext.GetPokerAgentRollInfoResult> GetPokerAgentRollInfo(GetPokerAgentRollInfoRt pRt) {
            List<DataContext.SUNERP.RollingContext.GetPokerAgentRollInfoResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.RollingContext.RollingDataContext _dc = new DataContext.SUNERP.RollingContext.RollingDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPokerAgentRollInfo(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pLineGrp, pRt.pCounterChipCode).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetPokerCommRateByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.RollingContext.GetProgramCentreAgentResult> GetProgramCentreAgent(GetProgramCentreAgentRt pRt, out string pMsg) {
            try {
                using (DataContext.SUNERP.RollingContext.RollingDataContext _dc = new DataContext.SUNERP.RollingContext.RollingDataContext(SUNERPRptConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    pMsg = "OK";
                    return _dc.GetProgramCentreAgent(pRt.pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetProgramCentreAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //2020-02-19 戶口名稱中有戶口黑名單時需要彈出提示
        public List<DataContext.SUNERP.RollingContext.GetBlackListInfoByMatchKeyV2Result> GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt, ref string pMsg) {
            List<DataContext.SUNERP.RollingContext.GetBlackListInfoByMatchKeyV2Result> _rtn = null;

            try {
                using (DataContext.SUNERP.RollingContext.RollingDataContext _dc = new DataContext.SUNERP.RollingContext.RollingDataContext(SUNERPRptConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;
                    _rtn = _dc.GetBlackListInfoByMatchKeyV2(JsonConvert.SerializeObject(pRt.pCheckLst), pRt.pCompNo, 'Y', ref strOut).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBlackListInfoByMatchKey", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

    }
}
