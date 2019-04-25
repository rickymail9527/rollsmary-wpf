using Newtonsoft.Json;
using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels.Agent;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.Web.Models;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Web;

namespace RollsMary.Web.Helpers {
    public class SyncApi {
        ApiUtil _util = new ApiUtil();
        //string __UOAppAddress = SysUtil.GetWebConfigValue("UOAppProtocol") + "://" + SysUtil.GetWebConfigValue("UOAppAddress");


        Data.Infos.Base.BaseInfo __baseInfo = new Data.Infos.Base.BaseInfo();
        Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
        Data.Infos.Agent.AgentInfo _agentInfo = new Data.Infos.Agent.AgentInfo();

        int? __errorCode = null;
        string __errMsg = String.Empty;

        #region "CaliApi for sync Agent from cali to Rollex"
        public ApiResult Process_ApiAgentFromQLine(ApiAgent pApiAgent, string pAction) {
            ApiResult _rtn = new ApiResult { Code = "1", Msg = string.Empty, Datetime = DateTime.Now };
            ApiAgentMapping _mapping = new ApiAgentMapping();
            try {
                //AgentCode-->New AgentCode
                //未完成
                if (string.IsNullOrEmpty(pApiAgent.wAgentCode) && pApiAgent.wAgentCode.StartsWith("Q")) {
                    _rtn.Msg = "Only agentCode start with Q allow to sync to suncity";
                    _rtn.Code = "2000";
                } else if (string.IsNullOrEmpty(pApiAgent.wLineGrp) && pApiAgent.wLineGrp != "Q") {
                    _rtn.Msg = "Only wLineGrp=Q allow to sync to suncity,current wLineGrp=" + pApiAgent.wLineGrp;
                    _rtn.Code = "2001";
                } else {
                    bool _isNew = false;

                    GetAgent_ForCaliApiResult _agent = null;
                    pApiAgent.wAgentCodeMappingSuncityCodeInList = pApiAgent.wAgentCodeMappingSuncityCodeInList ?? string.Empty;
                    List<GetAgent_ForCaliApiResult> _agentListresult = _webApiInfo.GetAgent_ForCaliApi(
                        new GetAgent_ForCaliApiRt() {
                            pSunAgentCodeIn = pApiAgent.wSuncityAgentCodeIn,
                            pAgentCode = pApiAgent.wAgentCode,
                            pImportRid = pApiAgent.RowID,
                            pType = pApiAgent.wType,
                            pAgentCodeMap = pApiAgent.wAgentCodeMappingSuncityCodeInList
                        }, ref __errMsg);

                    if (__errMsg != "OK") {
                        __errMsg = "GetAgent_ForCaliApi Error:" + __errMsg;
                        throw new Exception(__errMsg);
                    }

                    if (_agentListresult.Any())
                        _agent = _agentListresult.FirstOrDefault();


                    if (_agent == null) {
                        //insert
                        _isNew = true;
                        _agent = new GetAgent_ForCaliApiResult { RowID = 0, wAccountType = pApiAgent.wAccountType };
                        SysUtil.CopyClassProperties(pApiAgent, _agent);
                        _agent.RowID = 0;
                        _agent.wCompNo = 10;
                        _util.HttpContextCurrentAppSet("gbFromRollexCompNo", 10);
                        _agent.wCageCodeIn = "1000000001";
                        _agent.wImportRid = pApiAgent.RowID;
                        _agentInfo.QLineSyncInsertMAgent(new SetAgentRt() {
                            pAgentLstData = new List<Data.DataContext.AgentContext.GetAgent_ByKeyResult>() { _agent.CastWithPropertyNames<Data.DataContext.AgentContext.GetAgent_ByKeyResult>() },
                            bMainCompNo = _util.GetCompMainNo(),
                            bActionType = 'I'
                        }, ref __errorCode, ref __errMsg);

                        if (__errMsg != "OK") {
                            __errMsg = "QLineSyncInsertMAgent Error:" + __errMsg;
                            throw new Exception(__errMsg);
                        }
                    } else {
                        //Update Agent 
                        if (_agent.wType != pApiAgent.wType) {
                            string _errMsg = string.Format("suncity Type={0} Not match Cali={1}", _agent.wType, pApiAgent.wType);
                            throw new Exception(_errMsg);
                        }
                        ApiAgent _dbTempAgent = new ApiAgent();
                        SysUtil.CopyClassProperties(_agent, _dbTempAgent, true);
                        _util.HttpContextCurrentAppSet("gbFromRollexCompNo", _dbTempAgent.wCompNo);
                        string _agentCodeIn = _agent.wAgentCodeIn;
                        SysUtil.CopyClassProperties(pApiAgent, _agent);
                        //some fields no change
                        _agent.RowID = _dbTempAgent.RowID;
                        _agent.wCompNo = _dbTempAgent.wCompNo;
                        _agent.wCageCodeIn = _dbTempAgent.wCageCodeIn;
                        _agent.wAgentCode = _dbTempAgent.wAgentCode;
                        _agent.wAgentCodeIn = _dbTempAgent.wAgentCodeIn;
                        _agent.wType = _dbTempAgent.wType;
                        _agent.wLineGrp = _dbTempAgent.wLineGrp;
                        _agent.wAgentCode_Display = _dbTempAgent.wAgentCode_Display;
                        _agent.wAgentCode_Old = _dbTempAgent.wAgentCode_Old;
                        _agent.wAgentCode_Src = _dbTempAgent.wAgentCode_Src;
                        _agent.wSort1 = _dbTempAgent.wSort1;
                        _agent.wAgentLevel = Convert.ToInt32(_dbTempAgent.wAgentLevel);
                        _agent.wAllLevelAgentCodeIn = _dbTempAgent.wAllLevelAgentCodeIn;
                        _agent.wIVRPwd = string.IsNullOrEmpty(_agent.wIVRPwd) ? _dbTempAgent.wIVRPwd : _agent.wIVRPwd;
                        _agent.wAccountType = _dbTempAgent.wAccountType;
                        _agent.wAccountType1 = _dbTempAgent.wAccountType1;
                        char _StoreNegative;
                        if (char.TryParse(_dbTempAgent.wStoreNegative, out _StoreNegative)) {
                            _agent.wStoreNegative = _StoreNegative;
                        }
                        _agent.wStoreNegativeAmt = _dbTempAgent.wStoreNegativeAmt;
                        if (_agent.wImportRid == null) {
                            _agent.wImportRid = pApiAgent.RowID;
                        }
                        if (pApiAgent.SyncType != AgentSyncType.PhotoOnly.ToString()) {
                            _agentInfo.QLineSyncUpdateMagent(new SetAgentRt() {
                                pAgentLstData = new List<Data.DataContext.AgentContext.GetAgent_ByKeyResult>() { _agent.CastWithPropertyNames<Data.DataContext.AgentContext.GetAgent_ByKeyResult>() },
                                bMainCompNo = _util.GetCompMainNo(),
                                bActionType = 'U'
                            }, ref __errorCode, ref __errMsg);
                        }

                        if (__errMsg != "OK") {
                            __errMsg = "QLineSyncUpdateMagent Error:" + __errMsg;
                            throw new Exception(__errMsg);
                        }
                    }
                    _mapping.wCaliAgentCodeIn = pApiAgent.wOrigAgentCodeIn;
                    _mapping.wCaliLineGrp = pApiAgent.wOrigLineGrp;
                    _mapping.wSuncityAgentCodeIn = _agent.wAgentCodeIn;
                    _mapping.wSuncityLineGrp = _agent.wLineGrp;
                    _mapping.wSuncityRowID = _agent.RowID;

                    if (_agent != null & (_isNew || pApiAgent.SyncType != AgentSyncType.AgentOnly.ToString())) {
                        SaveAgentPhoto(_agent, pApiAgent);

                    }//end agent photo save
                }//end agent save

                _rtn.Code = "0";
                _rtn.Msg = JsonConvert.SerializeObject(_mapping);
                return _rtn;

            } catch (Exception ex) {
                _rtn.Code = "-1";
                _rtn.Msg = SysUtil.GetErrorMsg(ex);
                SysUtil.WriteWcfErrorLog(ex, "SYNC_DATA_OTHERLINE", JsonConvert.SerializeObject(pApiAgent));
            }
            return _rtn;
        }

        private void SaveAgentPhoto(GetAgent_ForCaliApiResult _agent, ApiAgent pApiAgent) {
            FileServerHelper fileServerHelper = new FileServerHelper();

            //pApiAgent.wPhoto
            if (!String.IsNullOrEmpty(pApiAgent.wPhoto)) {
                var _agentPhotoDoc = new Data.DataContext.BaseContext.GetDocumentResult() {
                    RowID = 0,
                    wCageCodeIn = pApiAgent.wCageCodeIn,
                    wCompNo = _agent.wCompNo,
                    wRefTable = "mAgent",
                    wRefRID = _agent.RowID,
                    wStatus = 'A',
                    wType = FileType.PHOTO.ToString(),
                    wUpdDt = pApiAgent.wPhotoDt,
                    wCategory = FileCategory.AGENT.ToString(),
                    wDesc = "",
                    wDocExt = "jpg",
                    wDocName = ""
                };

                if (fileServerHelper.TestConnectFileServer(ref __errMsg)) {
                    var docList = __baseInfo.SetDocument(new SetDocumentRt() {
                        pDocumentModel = new List<Data.DataContext.BaseContext.GetDocumentResult>() { _agentPhotoDoc },
                        bActionType = 'I'
                    }, ref __errorCode, ref __errMsg);
                    fileServerHelper.WriteFileToFileServer(_agentPhotoDoc.wCategory, _agentPhotoDoc.wRefRID.ToString(), _agentPhotoDoc.wType,
                                (long)docList[0].RowID, _agentPhotoDoc.wDocExt, Convert.FromBase64String(pApiAgent.wPhoto));
                }
            }

            //pApiAgent.wIDCopy
            if (!String.IsNullOrEmpty(pApiAgent.wIDCopy)) {
                var _agentIDCopyDoc = new Data.DataContext.BaseContext.GetDocumentResult() {
                    RowID = 0,
                    wCageCodeIn = pApiAgent.wCageCodeIn,
                    wCompNo = _agent.wCompNo,
                    wRefTable = "mAgent",
                    wRefRID = _agent.RowID,
                    wStatus = 'A',
                    wType = FileType.ID.ToString(),
                    wUpdDt = pApiAgent.wIDCopyDt,
                    wCategory = FileCategory.AGENT.ToString(),
                    wDesc = "",
                    wDocExt = "jpg",
                    wDocName = ""
                };

                if (fileServerHelper.TestConnectFileServer(ref __errMsg)) {
                    var docList = __baseInfo.SetDocument(new SetDocumentRt() {
                        pDocumentModel = new List<Data.DataContext.BaseContext.GetDocumentResult>() { _agentIDCopyDoc },
                        bActionType = 'I'
                    }, ref __errorCode, ref __errMsg);
                    fileServerHelper.WriteFileToFileServer(_agentIDCopyDoc.wCategory, _agentIDCopyDoc.wRefRID.ToString(), _agentIDCopyDoc.wType,
                                (long)docList[0].RowID, _agentIDCopyDoc.wDocExt, Convert.FromBase64String(pApiAgent.wPhoto));
                }
            }

            //pApiAgent.wPassport
            if (!String.IsNullOrEmpty(pApiAgent.wPassport)) {
                var _agentPassportDoc = new Data.DataContext.BaseContext.GetDocumentResult() {
                    RowID = 0,
                    wCageCodeIn = pApiAgent.wCageCodeIn,
                    wCompNo = _agent.wCompNo,
                    wRefTable = "mAgent",
                    wRefRID = _agent.RowID,
                    wStatus = 'A',
                    wType = FileType.PASSPORT.ToString(),
                    wUpdDt = pApiAgent.wPassportDt,
                    wCategory = FileCategory.AGENT.ToString(),
                    wDesc = "",
                    wDocExt = "jpg",
                    wDocName = ""
                };

                if (fileServerHelper.TestConnectFileServer(ref __errMsg)) {
                    var docList = __baseInfo.SetDocument(new SetDocumentRt() {
                        pDocumentModel = new List<Data.DataContext.BaseContext.GetDocumentResult>() { _agentPassportDoc },
                        bActionType = 'I'
                    }, ref __errorCode, ref __errMsg);
                    fileServerHelper.WriteFileToFileServer(_agentPassportDoc.wCategory, _agentPassportDoc.wRefRID.ToString(), _agentPassportDoc.wType,
                                (long)docList[0].RowID, _agentPassportDoc.wDocExt, Convert.FromBase64String(pApiAgent.wPassport));
                }
            }


            //pApiAgent.wAppForm
            if (!String.IsNullOrEmpty(pApiAgent.wAppForm)) {
                var _agentAppFormDoc = new Data.DataContext.BaseContext.GetDocumentResult() {
                    RowID = 0,
                    wCageCodeIn = pApiAgent.wCageCodeIn,
                    wCompNo = _agent.wCompNo,
                    wRefTable = "mAgent",
                    wRefRID = _agent.RowID,
                    wStatus = 'A',
                    wType = FileType.APPLICATION.ToString(),
                    wUpdDt = pApiAgent.wAppFormDt,
                    wCategory = FileCategory.AGENT.ToString(),
                    wDesc = "",
                    wDocExt = "jpg",
                    wDocName = ""
                };

                if (fileServerHelper.TestConnectFileServer(ref __errMsg)) {
                    var docList = __baseInfo.SetDocument(new SetDocumentRt() {
                        pDocumentModel = new List<Data.DataContext.BaseContext.GetDocumentResult>() { _agentAppFormDoc },
                        bActionType = 'I'
                    }, ref __errorCode, ref __errMsg);
                    fileServerHelper.WriteFileToFileServer(_agentAppFormDoc.wCategory, _agentAppFormDoc.wRefRID.ToString(), _agentAppFormDoc.wType,
                                (long)docList[0].RowID, _agentAppFormDoc.wDocExt, Convert.FromBase64String(pApiAgent.wAppForm));
                }
            }


            //pApiAgent.wSignature
            if (!String.IsNullOrEmpty(pApiAgent.wSignature)) {
                var _agentSignatureDoc = new Data.DataContext.BaseContext.GetDocumentResult() {
                    RowID = 0,
                    wCageCodeIn = pApiAgent.wCageCodeIn,
                    wCompNo = _agent.wCompNo,
                    wRefTable = "mAgent",
                    wRefRID = _agent.RowID,
                    wStatus = 'A',
                    wType = FileType.SIGNATURE.ToString(),
                    wUpdDt = pApiAgent.wSignatureDt,
                    wCategory = FileCategory.AGENT.ToString(),
                    wDesc = "",
                    wDocExt = "jpg",
                    wDocName = ""
                };

                if (fileServerHelper.TestConnectFileServer(ref __errMsg)) {
                    var docList = __baseInfo.SetDocument(new SetDocumentRt() {
                        pDocumentModel = new List<Data.DataContext.BaseContext.GetDocumentResult>() { _agentSignatureDoc },
                        bActionType = 'I'
                    }, ref __errorCode, ref __errMsg);
                    fileServerHelper.WriteFileToFileServer(_agentSignatureDoc.wCategory, _agentSignatureDoc.wRefRID.ToString(), _agentSignatureDoc.wType,
                                (long)docList[0].RowID, _agentSignatureDoc.wDocExt, Convert.FromBase64String(pApiAgent.wSignature));
                }
            }

        }
        #endregion "CaliApi for sync Agent from cali to Rollex"

        #region "CaliApi for sync customer from cali to Rollex"
        public ApiResult Process_ApiCustomerFromQLine(ApiCustomer pApi, string pAction) {
            ApiResult _rtn = new ApiResult { Code = "1", Msg = string.Empty, Datetime = DateTime.Now };
            try {
                pAction = (pAction ?? String.Empty).ToUpper();
                //GetCustomerByAgentCodeInResult _cust = null;
                //List<GetCustomerByAgentCodeInResult> _custLst = _webApiInfo.GetCustomerByAgentCodeIn(
                //    new GetCustomerByAgentCodeInRt() {
                //        pAgentCodeIn = pApi.wAgentCodeIn,
                //        pRollTranNo = null,
                //        pGroup = null,
                //        pPageSize = int.MaxValue,
                //        pPageNum = 1
                //    }, ref __errMsg);

                //if (_custLst.Any())
                //    _cust = _custLst.Where(p => p.wCustCName == pApi.wCustCName).OrderByDescending(q => q.wUpdDt).FirstOrDefault();
                GetCustomerAgentCodeInResult _cust = _agentInfo.GetCustomerAgentCodeIn(
                    new GetCustomerAgentCodeInRt() { pAgentCodeIn = pApi.wAgentCodeIn, pCustCName = pApi.wCustCName, bPageNum = 1, bPageSize = int.MaxValue }, ref __errMsg)
                    .OrderByDescending(q => q.wUpdDt).FirstOrDefault();

                if (pAction == "I" || pAction == "U") {
                    if (_cust != null) {
                        int _compNo = _cust.wCompNo;
                        string _agentCodeIn = _cust.wAgentCodeIn;
                        _cust = pApi.CastWithPropertyNames<GetCustomerAgentCodeInResult>();
                        _cust.wAgentCodeIn = _agentCodeIn;
                        _cust.wCompNo = _compNo;
                        _util.HttpContextCurrentAppSet("gbFromRollexCompNo", _compNo);

                        //if (!string.IsNullOrEmpty(pApi.wIsSetPassword) && pApi.wTelbCustomerID == "AA9999-0010") {   // 電投- 系統訪客戶口, 不能修改status //need to do
                        //    throw new DomainException(Lang.msgSystemDataCannotAmend);
                        //}

                        QSyncUpdatevwCustomer(_cust);
                    } else {
                        _util.HttpContextCurrentAppSet("gbFromRollexCompNo", 10);
                        _cust = new GetCustomerAgentCodeInResult { RowID = 0 };
                        _cust = pApi.CastWithPropertyNames<GetCustomerAgentCodeInResult>();
                        _cust.wCompNo = 10;
                        _cust.wCageCodeIn = "1000000001";
                        QSyncInsertMCustomer(_cust.CastWithPropertyNames<Data.DataContext.AgentContext.GetCustomer_ByRowIDResult>());
                    }
                    _rtn.Code = "0";
                } else if (pAction == "D") {
                    if (_cust != null) {
                        DeleteMCustomer(_cust.CastWithPropertyNames<Data.DataContext.AgentContext.GetCustomer_ByRowIDResult>());
                    }
                }
            } catch (Exception ex) {
                _rtn.Code = "-1";
                _rtn.Msg = SysUtil.GetErrorMsg(ex);
                SysUtil.WriteWcfErrorLog(ex, "SYNC_DATA_Q", JsonConvert.SerializeObject(pApi));
            }
            return _rtn;
        }
        #endregion "CaliApi for sync customer from cali to Rollex"

        #region "ApiCustomerPhoto"
        public ApiResult Process_ApiCustomerPhotoFromQLine(ApiCustomerPhoto pApi, string pAction) {
            ApiResult _rtn = new ApiResult { Code = "1", Msg = string.Empty, Datetime = DateTime.Now };
            try {

                //Wcf _wcf = new Wcf();
                //// _wcf.HttpContextCurrentAppSet("gbFromRollexCompNo", pApi.wCompNo);
                ////Get wRefIid first
                ////  string _caliAgentCodeIn = SyncUtil.GetAgentMappingCodeInFromSuncity(pApi.wAgentCodeIn);
                // .Where(q => q.wAgentCodeIn == pApi.wAgentCodeIn && q.wCustCName == pApi.wCustCName && q.wStatus == "A")
                GetCustomerAgentCodeInResult _cust = _agentInfo.GetCustomerAgentCodeIn(
                    new GetCustomerAgentCodeInRt() { pAgentCodeIn = pApi.wAgentCodeIn, pCustCName = pApi.wCustCName, bPageNum = 1, bPageSize = int.MaxValue }, ref __errMsg)
                    .OrderByDescending(q => q.wUpdDt).FirstOrDefault();
                if (_cust == null) {
                    _rtn.Msg = "mCustomer Not exist";
                    _rtn.Code = "200";
                    return _rtn;
                }

                FileServerHelper fileServerHelper = new FileServerHelper();

                pAction = (pAction == null) ? string.Empty : pAction.ToLower();
                //Insert
                if (pAction == "i" || pAction == "u") {
                    _rtn.Code = "0";
                    if (!String.IsNullOrEmpty(pApi.wIDCopy)) {
                        var _custID = new Data.DataContext.BaseContext.GetDocumentResult() {
                            RowID = 0,
                            wCageCodeIn = pApi.wCageCodeIn,
                            wCompNo = pApi.wCompNo,
                            wRefTable = "mCustomer",
                            wRefRID = pApi.wRefRid,
                            wStatus = 'A',
                            wType = FileType.ID.ToString(),
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wCategory = FileCategory.CUSTOMER.ToString(),
                            wDesc = "",
                            wDocExt = "jpg",
                            wDocName = ""
                        };

                        if (fileServerHelper.TestConnectFileServer(ref __errMsg)) {
                            var docList = __baseInfo.SetDocument(new SetDocumentRt() {
                                pDocumentModel = new List<Data.DataContext.BaseContext.GetDocumentResult>() { _custID },
                                bActionType = 'I'
                            }, ref __errorCode, ref __errMsg);
                            fileServerHelper.WriteFileToFileServer(_custID.wCategory, _custID.wRefRID.ToString(), _custID.wType,
                                        (long)docList[0].RowID, _custID.wDocExt, Convert.FromBase64String(pApi.wIDCopy));
                        }
                    }
                    if (!String.IsNullOrEmpty(pApi.wPhoto)) {
                        var _custPhoto = new Data.DataContext.BaseContext.GetDocumentResult() {
                            RowID = 0,
                            wCageCodeIn = pApi.wCageCodeIn,
                            wCompNo = pApi.wCompNo,
                            wRefTable = "mCustomer",
                            wRefRID = pApi.wRefRid,
                            wStatus = 'A',
                            wType = FileType.PHOTO.ToString(),
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wCategory = FileCategory.CUSTOMER.ToString(),
                            wDesc = "",
                            wDocExt = "jpg",
                            wDocName = "",
                            wUpdBy = 0
                        };
                        if (fileServerHelper.TestConnectFileServer(ref __errMsg)) {
                            var docList = __baseInfo.SetDocument(new SetDocumentRt() {
                                pDocumentModel = new List<Data.DataContext.BaseContext.GetDocumentResult>() { _custPhoto },
                                bActionType = 'I'
                            }, ref __errorCode, ref __errMsg);
                            fileServerHelper.WriteFileToFileServer(_custPhoto.wCategory, _custPhoto.wRefRID.ToString(), _custPhoto.wType,
                                        (long)docList[0].RowID, _custPhoto.wDocExt, Convert.FromBase64String(pApi.wPhoto));
                        }
                    }
                    if (!String.IsNullOrEmpty(pApi.wPassport)) {
                        var _custPassport = new Data.DataContext.BaseContext.GetDocumentResult() {
                            RowID = 0,
                            wCageCodeIn = pApi.wCageCodeIn,
                            wCompNo = pApi.wCompNo,
                            wRefTable = "mCustomer",
                            wRefRID = pApi.wRefRid,
                            wStatus = 'A',
                            wType = FileType.PASSPORT.ToString(),
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wCategory = FileCategory.CUSTOMER.ToString(),
                            wDesc = "",
                            wDocExt = "jpg",
                            wDocName = "",
                            wUpdBy = 0
                        };
                        if (fileServerHelper.TestConnectFileServer(ref __errMsg)) {
                            var docList = __baseInfo.SetDocument(new SetDocumentRt() {
                                pDocumentModel = new List<Data.DataContext.BaseContext.GetDocumentResult>() { _custPassport },
                                bActionType = 'I'
                            }, ref __errorCode, ref __errMsg);
                            fileServerHelper.WriteFileToFileServer(_custPassport.wCategory, _custPassport.wRefRID.ToString(), _custPassport.wType,
                                        (long)docList[0].RowID, _custPassport.wDocExt, Convert.FromBase64String(pApi.wPassport));
                        }
                    }
                    if (!String.IsNullOrEmpty(pApi.wAppForm)) {
                        var _custApp = new Data.DataContext.BaseContext.GetDocumentResult() {
                            RowID = 0,
                            wCageCodeIn = pApi.wCageCodeIn,
                            wCompNo = pApi.wCompNo,
                            wRefTable = "mCustomer",
                            wRefRID = pApi.wRefRid,
                            wStatus = 'A',
                            wType = FileType.APPLICATION.ToString(),
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wCategory = FileCategory.CUSTOMER.ToString(),
                            wDesc = "",
                            wDocExt = "jpg",
                            wDocName = "",
                            wUpdBy = 0
                        };
                        if (fileServerHelper.TestConnectFileServer(ref __errMsg)) {
                            var docList = __baseInfo.SetDocument(new SetDocumentRt() {
                                pDocumentModel = new List<Data.DataContext.BaseContext.GetDocumentResult>() { _custApp },
                                bActionType = 'I'
                            }, ref __errorCode, ref __errMsg);
                            fileServerHelper.WriteFileToFileServer(_custApp.wCategory, _custApp.wRefRID.ToString(), _custApp.wType,
                                        (long)docList[0].RowID, _custApp.wDocExt, Convert.FromBase64String(pApi.wAppForm));
                        }
                    }

                    _util.HttpContextCurrentAppSet("gbFromRollexCompNo", 10);
                }
                //delete
                else if (pAction == "d") {
                    var _ID = _webApiInfo.GetDocumentByCategoryType(new Data.RequestModels.WebApi.GetDocumentByCategoryTypeRt() {
                        pCategory = FileCategory.CUSTOMER.ToString(),
                        pRefRID = _cust.RowID,
                        pType = FileType.ID.ToString(),
                        bPageNum = 1,
                        bPageSize = 20
                    }, ref __errMsg).FirstOrDefault();
                    var _PHOTO = _webApiInfo.GetDocumentByCategoryType(new Data.RequestModels.WebApi.GetDocumentByCategoryTypeRt() {
                        pCategory = FileCategory.CUSTOMER.ToString(),
                        pRefRID = _cust.RowID,
                        pType = FileType.PHOTO.ToString(),
                        bPageNum = 1,
                        bPageSize = 20
                    }, ref __errMsg).FirstOrDefault();
                    var _PASSPORT = _webApiInfo.GetDocumentByCategoryType(new Data.RequestModels.WebApi.GetDocumentByCategoryTypeRt() {
                        pCategory = FileCategory.CUSTOMER.ToString(),
                        pRefRID = _cust.RowID,
                        pType = FileType.PASSPORT.ToString(),
                        bPageNum = 1,
                        bPageSize = 20
                    }, ref __errMsg).FirstOrDefault();
                    var _APPFORM = _webApiInfo.GetDocumentByCategoryType(new Data.RequestModels.WebApi.GetDocumentByCategoryTypeRt() {
                        pCategory = FileCategory.CUSTOMER.ToString(),
                        pRefRID = _cust.RowID,
                        pType = FileType.APPLICATION.ToString(),
                        bPageNum = 1,
                        bPageSize = 20
                    }, ref __errMsg).FirstOrDefault();

                    var pRtList = new List<Data.DataContext.BaseContext.GetDocumentResult>();
                    if (_ID != null) {
                        pRtList.Add(new Data.DataContext.BaseContext.GetDocumentResult() { RowID = _ID.RowID, });
                    }
                    if (_PHOTO != null) {
                        pRtList.Add(new Data.DataContext.BaseContext.GetDocumentResult() { RowID = _PHOTO.RowID });
                    }
                    if (_PASSPORT != null) {
                        pRtList.Add(new Data.DataContext.BaseContext.GetDocumentResult() { RowID = _PASSPORT.RowID });
                    }
                    if (_APPFORM != null) {
                        pRtList.Add(new Data.DataContext.BaseContext.GetDocumentResult() { RowID = _APPFORM.RowID });
                    }

                    var docList = __baseInfo.SetDocument(new SetDocumentRt() {
                        pDocumentModel = pRtList,
                        bActionType = 'D'
                    }, ref __errorCode, ref __errMsg);
                }

                _rtn.Code = (__errorCode ?? 0).ToString();
                _rtn.Msg = __errMsg;
            } catch (Exception ex) {
                _rtn.Code = "-1";
                _rtn.Msg = SysUtil.GetErrorMsg(ex);
                SysUtil.WriteWcfErrorLog(ex, "SYNC_DATA_Q", JsonConvert.SerializeObject(pApi));
            }
            return _rtn;
        }
        #endregion "ApiCustomerPhoto"

        //public void InsertMAgent(GetAgent_ForCaliApiResult row) {
        //    ForInsertMAgent(row, false);
        //}
        //public void QLineSyncInsertMAgent(GetAgent_ForCaliApiResult row) {
        //    ForInsertMAgent(row, true);
        //}

        //private void ForInsertMAgent(GetAgent_ForCaliApiResult row, bool isSyncFromQLine = false) {
        //    //未完成 Process_TranLog
        //    string _updAgentError = String.Empty;
        //    try {
        //        int _tempCompNo = (_util.GetCompMainNo() == -1) ? row.wCompNo : _util.GetCompMainNo();
        //        if (isSyncFromQLine) {
        //            _tempCompNo = 10;
        //        }

        //        RollsMary.Data.DataContext.WebApiContext.GetAgent_ByKeyResult _row = _webApiInfo.ForInsertUpdAgent(
        //               new ForInsertAgentRt() {
        //                   bMainCompNo = _tempCompNo,
        //                   pAgentData = row,
        //                   bActionType = 'I'
        //               }, ref __errorCode, ref _updAgentError);
        //        if (_updAgentError != "OK") {
        //            throw new Exception(_updAgentError);
        //        }
        //        if (_row != null) {
        //            row.wUpdDt = _row.wUpdDt;
        //            row.wCreateDate = _row.wCreateDate;
        //            row.RowID = _row.RowID;
        //            row.wAgentCodeIn = _row.wAgentCodeIn;
        //            row.wCurAgentCodeIn = _row.wCurAgentCodeIn; // no use now
        //            row.wCurAgentCode = _row.wCurAgentCode; // no use now            
        //            row.wSubCode = _row.wSubCode;    //Subcode       
        //            row.wLineGrp = _row.wLineGrp;    // for Individual line filter eg. V
        //            row.wSort1 = _row.wSort1;
        //            row.wSort2 = _row.wSort2;
        //            row.wSort3 = _row.wSort3;
        //            row.wAllLevelAgentCodeIn = _row.wAllLevelAgentCodeIn;
        //            row.wEName = _row.wEName;
        //            row.wNickName = _row.wNickName;
        //            row.wAddress = _row.wAddress;
        //            row.wTel = _row.wTel;
        //            row.wTelSMS = _row.wTelSMS;
        //            row.wTelSMS_Roll = _row.wTelSMS_Roll;
        //            row.wTelSMS_OpIntroducer = _row.wTelSMS_OpIntroducer;
        //            row.wTelOther = _row.wTelOther;
        //            row.wIDNo = _row.wIDNo;
        //            row.wIDExpireDate = row.wIDExpireDate;
        //            row.wNationality = _row.wNationality;
        //            row.wProvince = _row.wProvince;
        //            row.wRemark = _row.wRemark;
        //            row.wGroupRemark = _row.wGroupRemark;
        //            row.wWebPassword = _row.wWebPassword;
        //            row.wIntroducerCodeIn = _row.wIntroducerCodeIn;
        //            row.wIntroducerCodeIn2 = _row.wIntroducerCodeIn2;
        //            row.wMemberCardNo = _row.wMemberCardNo;
        //            row.wAuOtherRemark = _row.wAuOtherRemark;
        //            row.wAccountType = _row.wAccountType;
        //            row.wAccountType1 = _row.wAccountType1;
        //            row.wIntroducerStaff = _row.wIntroducerStaff;
        //            //row.wAgentCode_Src = _row.wAgentCode_Src;
        //            row.wIDType = _row.wIDType;
        //            row.wOthersIDType = _row.wOthersIDType;

        //            row.wCanBeElite = _row.wCanBeElite;
        //            row.wIsInterestedInGoft = _row.wIsInterestedInGoft;
        //            row.wIsBindingMobileSunApps = _row.wIsBindingMobileSunApps;
        //            row.wIsNameCardProvided = _row.wIsNameCardProvided;
        //            row.wOverseasVIPExp = _row.wOverseasVIPExp;
        //            row.wOverseasVIPExpDtl = _row.wOverseasVIPExpDtl;
        //            row.wSpokenLang = _row.wSpokenLang;
        //            row.wSpokenOther = _row.wSpokenOther;
        //            row.wWrittenLang = _row.wWrittenLang;
        //            row.wContactMethod = _row.wContactMethod;
        //            row.wAgentType = _row.wAgentType;
        //            row.wLevelType = _row.wLevelType;
        //            row.wHoldStoreCashChip = _row.wHoldStoreCashChip;
        //            row.wStoreNegativeAmt = _row.wStoreNegativeAmt;

        //            List<GetAgentByRowIDResult> _GetAgentByRowIDResult = _webApiInfo.GetAgentByRowID(new RollsMary.Data.RequestModels.GetByRowIdRt() { RowID = _row.RowID }, ref __errMsg);
        //            row.wAgentCode_Src = _GetAgentByRowIDResult.FirstOrDefault().wAgentCode_Src;
        //            row.wAgentCode_Display = _GetAgentByRowIDResult.FirstOrDefault().wAgentCode_Display;
        //            row.wAgentCode = _GetAgentByRowIDResult.FirstOrDefault().wAgentCode;

        //            row.wOccupation = _row.wOccupation;
        //            row.wPost = _row.wPost;
        //            row.wAssetsReport = _row.wAssetsReport;
        //            row.wOverseasTimes = _row.wOverseasTimes;
        //            row.wOverseasArea = _row.wOverseasArea;
        //            row.wOverseasFrequency = _row.wOverseasFrequency;
        //            row.wOtherCageCredit = _row.wOtherCageCredit;
        //            row.wOtherCage = _row.wOtherCage;
        //            row.wOtherCageType = _row.wOtherCageType;
        //            row.wExpTerminate = _row.wExpTerminate;
        //            row.wExpAutoTransfer = _row.wExpAutoTransfer;
        //            row.wEliteMember = _row.wEliteMember;

        //            //Sync to CRM
        //            if (_row.wStatus == 'A') {
        //                Data.RequestModels.Base.WriteApiLogRt _log = new Data.RequestModels.Base.WriteApiLogRt() {
        //                    pCompNo = _tempCompNo,
        //                    pApiName = "insertMAgent",
        //                    pQueryStr = String.Empty,
        //                    pPostData = String.Empty,
        //                    pTranType = "O",
        //                    pSrc = "Rollex",
        //                    pResponse = String.Empty,
        //                    pReferRID = row.RowID,
        //                    pStatus = "O",
        //                    pFailCnt = 0
        //                };

        //                __baseInfo.WriteApiLog(_log, ref __errorCode, ref __errMsg);
        //            }

        //            //Sync To UOApp
        //            if (row.wType == "AGENT" || row.wType == "AUTH") {
        //                Dictionary<string, string> _dict = new Dictionary<string, string>() {
        //                    {"acsid", row.wAgentCodeIn},
        //                    {"AgentType", row.wType},
        //                    {"AgentCode", row.wAgentCode},
        //                    {"CardNo", string.Empty},
        //                    {"AgentCName", row.wCName},
        //                    {"AgentEName", row.wEName},
        //                    {"Sex", row.wSex.ToString()},
        //                    {"Nationality", row.wNationality},
        //                    {"AccountTypeName", ""},
        //                    {"BirthDate", row.wBirthDate == null? "":row.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
        //                    {"Tel", ""},
        //                    {"IdCardNo", row.wIDNo},
        //                    {"IdCardType", row.wIDType},
        //                    {"ActionType", "I"},
        //                    {"Status", row.wStatus == 'A'?"A":"D"},
        //                };

        //                PostDataToRESTSimple(__UOAppAddress + "CustomerData/CustomerInformation", _dict, "UOAppAgent", row.RowID, false);
        //            }

        //            // Boss Tel
        //            if (row.wType == "AUTH" && (row.wAuthIdentity == "BOSS" || row.wAuthIdentity == "OWNER")) {
        //                List<RollsMary.Data.DataContext.WebApiContext.GetUOAPP_AgentResult> _uoAgentLst =
        //                    _webApiInfo.GetUOAPP_Agent(new GetUOAPP_AgentRt() { pAgentCodeIn = null, pAgentCode = row.wAgentCode, pUpdDt = null }, ref __errMsg);

        //                RollsMary.Data.DataContext.WebApiContext.GetUOAPP_AgentResult _uoAgent = null;
        //                if (_uoAgentLst.Any())
        //                    _uoAgent = _uoAgentLst.FirstOrDefault();

        //                if (_uoAgent != null) {
        //                    //Some line dun join app
        //                    string _bossOrOwnerTel = _uoAgent.wBossTel;
        //                    string[] _excludeLine = { "V", "U", "Q" };
        //                    if (_excludeLine.Contains(_uoAgent.wLineGrp)) _bossOrOwnerTel = string.Empty;
        //                    Dictionary<string, string> _dict = new Dictionary<string, string>()				        {
        //                    {"acsid", _uoAgent.wAgentCodeIn},
        //                    {"AgentType", _uoAgent.wType},
        //                    {"AgentCode", _uoAgent.wAgentCode},
        //                    {"CardNo", _uoAgent.wCardNo},
        //                    {"AgentCName", _uoAgent.wCName},
        //                    {"AgentEName", _uoAgent.wEName},
        //                    {"Sex", _uoAgent.wSex.ToString()},
        //                    {"Nationality", _uoAgent.wNationality},
        //                    {"AccountTypeName", _uoAgent.wAccountTypeName},
        //                    {"BirthDate", _uoAgent.wBirthDate == null? "":_uoAgent.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
        //                    {"Tel", _bossOrOwnerTel},
        //                    {"IdCardNo", _uoAgent.wIDNo},
        //                    {"IdCardType", _uoAgent.wIDType},
        //                    {"ActionType", "U"},
        //                    {"Status", _uoAgent.wStatus == 'A'?"A":"D"},
        //                    {"IsShareHolder", (_uoAgent.wCapitalAmt??0) > 0? "Y":"N"}
        //                };

        //                    PostDataToRESTSimple(__UOAppAddress + "CustomerData/CustomerInformation", _dict, "UOAppAgent", row.RowID, false);
        //                }
        //            }

        //            //@2014-6-25 Insert mAgent to Smartsoft Push API
        //            if (row.wType == "AGENT" || row.wType == "AUTH" || row.wType == "STORE") {
        //                if (!isSyncFromQLine) {
        //                    _webApiInfo.SynRecToOthLineGrp(
        //                        new SynRecToOthLineGrpRt() {
        //                            pCompMainNo = _util.GetCompMainNo(),
        //                            pTableName = "mAgent",
        //                            pRowId = row.RowID,
        //                            pActionType = "I",
        //                            pAgentLineGrp = row.wLineGrp,
        //                            pSyncType = "DEFAULT",
        //                            pIsPostNow = false
        //                        }, ref __errorCode, ref __errMsg);
        //                }
        //            }

        //            //Process_TranLog("mAgent", RecOperate.Ins, row); /// need to do
        //        }
        //        else {
        //            SysUtil.WriteErrorLog(_util.GetCompMainNo(), _util.GetCompNo(), "MAgentInsert",
        //                Convert.ToDateTime(row.wUpdDt).ToString(ConstantString.STR_DATETIME) + "," + row.wAgentCode + "," + row.wAgentCodeIn);

        //            string _errMessage = (_updAgentError != "") ? _updAgentError : "SP No Return";
        //            throw new Exception(_errMessage);
        //        }
        //    }
        //    catch (Exception ex) {
        //        SysUtil.WriteErrorLog(_util.GetCompMainNo(), _util.GetCompNo(), "MAgentInsert", ex.Message + ex.StackTrace);
        //        string _errMessage = SysUtil.GetErrorMsg(ex);
        //        throw new Exception("Unhandled Exception" + _errMessage);
        //    }

        //    /*
        //     * ****************  --- no use --- **********************************
        //    ////Check AgentCode Exists
        //    //if ((row.wType == "AGENT" || row.wType == "STORE" || row.wType == "STOREC"))
        //    //{
        //    //    if (ObjectContext.mAgent.Where(q => q.wAgentCode == row.wAgentCode && q.wStatus == "A" && (q.wType == "AGENT" || q.wType == "STORE" || q.wType == "STOREC")).Any())
        //    //    {
        //    //        throw new DomainException("AgentCode Exists");
        //    //    }
        //    //}

        //    ////Code In
        //    //if (row.RowID == 0)
        //    //{
        //    //    row.RowID = GetRowID("mAgent");
        //    //    row.wAgentCodeIn = row.RowID.ToString();
        //    //}
        //    ////mAgent.wAgentCodeIn = GetRowID("wAgentCodeIn").ToString();
        //    //row.wCurAgentCodeIn = ""; // no use now
        //    //row.wCurAgentCode = ""; // no use now            
        //    //row.wSubCode = "";   //Subcode
        //    //row.wLineGrp = row.wAgentCode.Substring(0, 1);    // for Individual line filter eg. V
        //    //row.wSort1 = "";
        //    //row.wSort2 = "";
        //    //row.wSort3 = "";
        //    ////
        //    //if (row.wType == "AGENT")
        //    //{
        //    //    //foreach (char _c in row.wAgentCode.ToCharArray().Reverse())
        //    //    //{
        //    //    //    if (!char.IsNumber(_c) && row.wSubCode.Length <= 2) row.wSubCode = _c.ToString() + row.wSubCode;
        //    //    //    else break;
        //    //    //}
        //    //}
        //    ////UpLevelAgent
        //    //if (ObjectContext.mAgent.Where(q => q.wAgentCodeIn == row.wUpLvlAgentCodeIn).Any())
        //    //{
        //    //    mAgent _upLvAgent = ObjectContext.mAgent.Where(q => q.wAgentCodeIn == row.wUpLvlAgentCodeIn).FirstOrDefault();
        //    //    row.wAllLevelAgentCodeIn = _upLvAgent.wAllLevelAgentCodeIn + row.wAgentCodeIn + "|";
        //    //}
        //    //else
        //    //{
        //    //    row.wAllLevelAgentCodeIn = "|" + row.wAgentCodeIn.Trim() + "|";
        //    //}
        //    //row.wEName = row.wEName ?? "";
        //    //row.wNickName = row.wNickName ?? "";
        //    //row.wAddress = row.wAddress ?? "";
        //    //row.wTel = row.wTel ?? "";
        //    //row.wTelSMS = row.wTelSMS ?? "";
        //    //row.wTelSMS_Roll = row.wTelSMS_Roll ?? "";
        //    //row.wIDNo = row.wIDNo ?? "";
        //    //row.wNationality = row.wNationality ?? "";
        //    //row.wProvince = row.wProvince ?? "";
        //    //row.wRemark = row.wRemark ?? "";
        //    //row.wGroupRemark = row.wGroupRemark ?? "";
        //    //row.wWebPassword = row.wWebPassword ?? "";
        //    //row.wIntroducerCodeIn = row.wIntroducerCodeIn ?? "";
        //    //row.wIntroducerCodeIn2 = row.wIntroducerCodeIn2 ?? "";
        //    //row.wMemberCardNo = row.wMemberCardNo ?? "";
        //    //row.wAuOtherRemark = row.wAuOtherRemark ?? "";
        //    //row.wAccountType = row.wAccountType ?? "";
        //    //row.wAccountType1 = row.wAccountType1 ?? "";

        //    //if ((row.EntityState != EntityState.Detached))
        //    //{
        //    //    this.ObjectContext.ObjectStateManager.ChangeObjectState(row, EntityState.Added);
        //    //}
        //    //else
        //    //{
        //    //    this.ObjectContext.mAgent.AddObject(row);
        //    //}
        //    ////
        //    //this.ObjectContext.SaveChanges();  // need persist save before add Agent Level, otherwise can't search
        //    //AddSyncLog(row, null, row.wUpdBy);
        //    ////
        //    //if (row.wType == "AGENT")
        //    //{
        //    //    int _backup = this.ObjectContext.CommandTimeout ?? 0;
        //    //    this.ObjectContext.CommandTimeout = 600;
        //    //    try
        //    //    {
        //    //        string pAgentCodeIn = row.wAgentCodeIn;
        //    //        // Add AgentLevel                
        //    //        Process_AgentLevel(row, "new");
        //    //        // Add Settlement Item Set Record
        //    //        this.ObjectContext.SaveChanges();
        //    //        string _periodCodeIn = row.wCompNo.ToString() + "_" + HttpContextCurrentAppGet("gbYearMth").ToString() + "_00";
        //    //        string _effectYearMth = HttpContextCurrentAppGet("gbYearMth").ToString();
        //    //        Process_SettleItemSetCreate(_periodCodeIn, pAgentCodeIn);
        //    //        // Add Settlement ITem Level
        //    //        Process_SettleItemSetLevelCreate(_effectYearMth, pAgentCodeIn);
        //    //        this.ObjectContext.CommandTimeout = _backup;
        //    //    }
        //    //    catch (Exception e)
        //    //    {
        //    //        Add_ErrorLog(GetCompMainNo(), GetCompNo(), "mAgent-InsertAgent", "wAgentCode: " + row.wAgentCode + ", " +
        //    //                     e.InnerException.Message);
        //    //        this.ObjectContext.CommandTimeout = _backup;
        //    //    }
        //    //}
        //     ******************  --- no use --- **********************************/
        //}

        //public void UpdateMAgent(GetAgent_ForCaliApiResult currentmAgent) {
        //    ForUpdateMAgent(currentmAgent, false);
        //}
        //public void QLineSyncUpdateMagent(GetAgent_ForCaliApiResult currentmAgent) {
        //    ForUpdateMAgent(currentmAgent, true);
        //}
        //public void ForUpdateMAgent(GetAgent_ForCaliApiResult currentmAgent, bool isSyncFromQLine = false) {
        //    /*
        //    mAgent _orgData = this.ObjectContext.mAgent.Where(q => q.RowID == currentmAgent.RowID).SingleOrDefault();
        //    this.__orgData = _orgData;

        //    int _compNo = 0;
        //    try {
        //        bool _isQLine = (currentmAgent.wLineGrp == "Q") ? true : false;
        //        bool _terminable = false;
        //        if (_isQLine) {
        //            Dictionary<string, string> _parameters = new Dictionary<string, string>()
        //                    {
        //                        {"apiName","CheckAgentTerminable"},
        //                        {"suncityAgentCodeIn", currentmAgent.wAgentCodeIn}
        //                    };
        //            string _response = PostDataImmediately("CaliApiURL", _parameters);
        //            _terminable = (_response.Contains("true")) ? true : false;
        //        }

        //        // Check the record exist if exist can't terminate
        //        if (currentmAgent.wType != "AUTH" && currentmAgent.wStatus == "T") {
        //            spqGetAgentAnyTranResult _anyTran = GetAgentAnyTran(currentmAgent.wAgentCodeIn).FirstOrDefault();
        //            if (_anyTran.wChipTranCnt != 0 || _anyTran.wExpTranCnt != 0 || _anyTran.wIOUTranCnt != 0 || _anyTran.wRollTranCnt != 0 ||
        //                _anyTran.wDownAgentCnt != 0 || _anyTran.wOtherCnt != 0 || (_terminable == false && _isQLine)) {
        //                throw new Exception(Lang.msgAgentHasTran);
        //            }
        //        }
        //        // Update
        //        _compNo = _util.GetCompMainNo();

        //        GetAgent_ByKeyResult _row = _webApiInfo.ForInsertUpdAgent(
        //               new ForInsertAgentRt() {
        //                   bMainCompNo = _compNo,
        //                   pAgentData = currentmAgent,
        //                   bActionType = 'U'
        //               }, ref __errorCode, ref __errMsg);

        //        if (__errorCode != 0) {
        //            SysUtil.WriteErrorLog(_util.GetCompMainNo(), _compNo, "MAgentUpdate", __errMsg);
        //        }

        //        Data.RequestModels.Base.WriteApiLogRt _log = new Data.RequestModels.Base.WriteApiLogRt() {
        //            pCompNo = _util.GetCompMainNo(),
        //            pApiName = "updateMAgent",
        //            pQueryStr = String.Empty,
        //            pPostData = String.Empty,
        //            pTranType = "O",
        //            pSrc = "Rollex",
        //            pResponse = String.Empty,
        //            pReferRID = currentmAgent.RowID,
        //            pStatus = "O",
        //            pFailCnt = 0
        //        };

        //        __baseInfo.WriteApiLog(_log, ref __errorCode, ref __errMsg);

        //        //Sync To UOApp
        //        if (currentmAgent.wType == "AGENT" || currentmAgent.wType == "AUTH") {
        //            //var _qAgentCard = GetMAgentMainCardByAgentCodeIn(currentmAgent.wAgentCodeIn);
        //            var _uoAgent = ObjectContext.UOAPP_vwAgent.Where(q => q.wAgentCodeIn == currentmAgent.wAgentCodeIn).FirstOrDefault();  // [spq].[GetUOAPP_Agent] need to do

        //            if (_uoAgent != null) {
        //                Dictionary<string, string> _dict = new Dictionary<string, string>()
        //                {
        //                    {"acsid", _uoAgent.wAgentCodeIn},
        //                    {"AgentType", _uoAgent.wType},
        //                    {"AgentCode", _uoAgent.wAgentCode},
        //                    {"CardNo", _uoAgent.wCardNo},
        //                    {"AgentCName", _uoAgent.wCName},
        //                    {"AgentEName", _uoAgent.wEName},
        //                    {"Sex", _uoAgent.wSex},
        //                    {"Nationality", _uoAgent.wNationality},
        //                    {"AccountTypeName", _uoAgent.wAccountTypeName},
        //                    {"BirthDate", _uoAgent.wBirthDate == null? "":_uoAgent.wBirthDate.Value.ToString("yyyy-MM-dd")},
        //                    {"Tel", _uoAgent.wBossTel},
        //                    {"IdCardNo", _uoAgent.wIDNo},
        //                    {"IdCardType", _uoAgent.wIDType},
        //                    {"ActionType", "U"},
        //                    {"Status", _uoAgent.wStatus == "A"?"A":"D"},
        //                    {"IsShareHolder", (_uoAgent.wCapitalAmt??0) > 0? "Y":"N"}
        //                };

        //                PostDataToRESTSimple(__UOAppAddress + "CustomerData/CustomerInformation", _dict, "UOAppAgent", currentmAgent.RowID, false);
        //            }
        //        }

        //        //@2014-6-25 Update mAgent Sync to other Rolling System
        //        if (currentmAgent.wType == "AGENT" || currentmAgent.wType == "AUTH" || currentmAgent.wType == "STORE") {
        //            if (!isSyncFromQLine) {
        //                _webApiInfo.SynRecToOthLineGrp(
        //                        new SynRecToOthLineGrpRt() {
        //                            pCompMainNo = _util.GetCompMainNo(),
        //                            pTableName = "mAgent",
        //                            pRowId = currentmAgent.RowID,
        //                            pActionType = "U",
        //                            pAgentLineGrp = currentmAgent.wLineGrp,
        //                            pSyncType = "AGENTONLY",
        //                            pIsPostNow = false
        //                        }, ref __errMsg);
        //            }
        //        }

        //        Process_TranLog("mAgent", RecOperate.Upd, currentmAgent);
        //    }
        //    catch (Exception ex) {
        //        string _innerExceptionMessage = string.Empty;
        //        if (ex.InnerException != null)
        //            _innerExceptionMessage = ex.InnerException.Message + Environment.NewLine;
        //        SysUtil.WriteErrorLog(_compNo, _util.GetCompNo(), "MAgentUpdate", _innerExceptionMessage + ex.Message + ex.StackTrace);
        //        throw new Exception(ex.Message);
        //    }

        //    //currentmAgent.wSubCode = ""; //Subcode
        //    //currentmAgent.wLineGrp = currentmAgent.wAgentCode.Substring(0, 1);    // for Individual line filter eg. V
        //    ////
        //    ////if (currentmAgent.wType == "AGENT")
        //    ////{
        //    ////    foreach (char _c in currentmAgent.wAgentCode.ToCharArray().Reverse())
        //    ////    {
        //    ////        if (!char.IsNumber(_c) && currentmAgent.wSubCode.Length <= 2) currentmAgent.wSubCode = _c.ToString() + currentmAgent.wSubCode;
        //    ////        else break;
        //    ////    }
        //    ////}
        //    //// Update Agent Code
        //    //if (currentmAgent.wType == "AGENT")
        //    //{
        //    //    // Update Authoizer
        //    //    if (ObjectContext.mAgent.Where(q => q.wType == "AUTH" & q.wUpLvlAgentCodeIn == currentmAgent.wAgentCodeIn).Any())
        //    //    {
        //    //        foreach (mAgent _auth in ObjectContext.mAgent.Where(q => q.wType == "AUTH" & q.wUpLvlAgentCodeIn == currentmAgent.wAgentCodeIn))
        //    //        {
        //    //            _auth.wAgentCode = currentmAgent.wAgentCode;
        //    //            UpdateMAgent(_auth);
        //    //        }
        //    //    }
        //    //    // Update Related Old Agent
        //    //    //if (ObjectContext.mAgent.Where(q => q.wType == "AGENT" & q.wCurAgentCodeIn == currentmAgent.wAgentCodeIn).Any())
        //    //    //{
        //    //    //    foreach (mAgent _oldAgent in ObjectContext.mAgent.Where(q => q.wType == "AGENT" & q.wCurAgentCodeIn == currentmAgent.wAgentCodeIn))
        //    //    //    {
        //    //    //        _oldAgent.wCurAgentCode = currentmAgent.wAgentCode;
        //    //    //        UpdateMAgent(_oldAgent);
        //    //    //    }
        //    //    //}

        //    //    if (currentmAgent.wStatus == "T")
        //    //    {
        //    //        spqGetAgentAnyTranResult _anyTran = GetAgentAnyTran(currentmAgent.wAgentCodeIn).FirstOrDefault();
        //    //        if (_anyTran.wChipTranCnt != 0 || _anyTran.wExpTranCnt != 0 || _anyTran.wIOUTranCnt != 0 || _anyTran.wRollTranCnt !=0)
        //    //        {
        //    //            throw new DomainException("Agent Has Tran");
        //    //        }
        //    //    }
        //    //}
        //    //DateTime? lastUpdDt = this.ObjectContext.mAgent.Where(q => q.RowID == currentmAgent.RowID).FirstOrDefault().wUpdDt;
        //    //this.ObjectContext.mAgent.ApplyCurrentValues(currentmAgent);
        //    //AddSyncLog(currentmAgent, lastUpdDt, currentmAgent.wUpdBy);
        //     */
        //}


        public void QSyncUpdatevwCustomer(GetCustomerAgentCodeInResult row) {
            ForUpdatevwCustomer(row, true);
        }

        public void ForUpdatevwCustomer(GetCustomerAgentCodeInResult row, bool isSyncFromQLine = false) {
            //vwCustomer _orgData = this.ObjectContext.vwCustomer.Where(q => q.RowID == row.RowID).FirstOrDefault();
            //this.__orgData = _orgData;

            if (!string.IsNullOrEmpty(row.wTelbCustomerID) && row.wTelbCustomerID == "AA9999-0010") {   // 電投- 系統訪客戶口, 不能修改status
                throw new Exception(Lang.global_msgSystemDataCannotAmend);
            }

            if (row.wIsSetCustomerID == "Y" && !string.IsNullOrEmpty(row.wAgentCodeIn)) {
                if (string.IsNullOrEmpty(row.wTelbCustomerID)) {
                    Int64 _rowID = 0;
                    long? _nextRowId = null;
                    _webApiInfo.GetCustomerLoginSeqNo(row.wAgentCodeIn, _nextRowId);
                    _rowID = Convert.ToInt64(_nextRowId.Value);
                    row.wTelbCustomerID = ((row.wAgentCode_Old ?? "") == "" ? row.wAgentCode : row.wAgentCode_Old) + "-" + String.Format("{0:D4}", _rowID);
                }
            }

            if (row.wIsSetPassword == "Y") {
                bool _cont = true;
                //byte[] _rndByte = new byte[4];
                int _rndInt;
                int _genCount = 0;
                string _actionCode = "";
                Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);
                string _encrptActionCode = "";
                //_rndByte[0] = Convert.ToByte(_rnd1.Next(97, 122));
                //_rndByte[1] = Convert.ToByte(_rnd1.Next(97, 122));
                //_rndByte[2] = Convert.ToByte(_rnd1.Next(97, 122));
                //_rndByte[3] = Convert.ToByte(_rnd1.Next(97, 122));
                _rndInt = _rnd1.Next(100000, 999999);
                // Convert the new byte[] into a char[] and then into a string.
                //Encoding utf8 = Encoding.UTF8;
                //char[] utf8Chars = new char[utf8.GetCharCount(_rndByte, 0, _rndByte.Length)];
                //utf8.GetChars(_rndByte, 0, _rndByte.Length, utf8Chars, 0);
                // Action Code
                //_actionCode = String.Format("{0}{1}{2}{3}{4}", utf8Chars[0].ToString(), utf8Chars[1].ToString(), utf8Chars[2].ToString(), utf8Chars[3].ToString(), _rndInt.ToString());
                _actionCode = _rndInt.ToString();
                _genCount = _genCount + 1;
                // Check Existed
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Lang.wSalt;
                _encrptActionCode = _symCrpt.Encrypt(_actionCode);
                row.wTelbPw = _encrptActionCode;
            }


            row.wUpdDt = DateTime.UtcNow.AddHours(8);
            var _data = _agentInfo.GetCustomer_ByRowID(new Data.RequestModels.GetByRowIdRt() { RowID = row.RowID }, ref __errMsg);
            //mCustomer _data = this.ObjectContext.mCustomer.Where(q => q.RowID == row.RowID).FirstOrDefault();
            _data.wCustCName = row.wCustCName;
            _data.wCustEName = row.wCustEName;
            _data.wIDNo = row.wIDNo;
            _data.wNickName = row.wNickName;
            _data.wFeatureRemark = row.wFeatureRemark;
            _data.wLikeRemark = row.wLikeRemark;
            _data.wAddress = row.wAddress;
            _data.wOccupation = row.wOccupation;
            _data.wPost = row.wPost;
            _data.wSex = row.wSex;
            _data.wBirthDate = row.wBirthDate;
            _data.wBirthNationality = row.wBirthNationality;
            _data.wIDType = row.wIDType;
            _data.wIDNationality = row.wIDNationality;
            _data.wStatus = row.wStatus;
            _data.wUpdBy = row.wUpdBy;
            _data.wUpdDt = row.wUpdDt;
            _data.wIsTelbet = row.wIsTelbet;
            _data.wTelbCustomerID = row.wTelbCustomerID;
            _data.wTelbPw = row.wTelbPw;
            _data.wTelbSMS = row.wTelbSMS;
            _data.wTelbCreditType = row.wTelbCreditType;
            _data.wTelbCredit = row.wTelbCredit;
            _data.wTelbExpireDate = row.wTelbExpireDate;
            _data.wTelbCurrCode = row.wTelbCurrCode;
            _data.wTelbWrittenLang = row.wTelbWrittenLang;


            _agentInfo.SetCustomer(new Data.RequestModels.Agent.SetCustomerRt() {
                bActionType = 'U',
                bNonceToken = !isSyncFromQLine ? "" : "QLine",
                pCustomerData = new List<Data.DataContext.AgentContext.GetCustomer_ByRowIDResult>() { _data }
            }, ref __errorCode, ref __errMsg);
            ////UpdateEChipTran(_data);
            //if (!isSyncFromQLine) {
            //    UpdateMCustomer(_data);
            //}
            //else {
            //    QSyncUpdateMCustomer(_data);
            //}

            ////New Depositor?


            //Process_TranLog("vwCustomer", RecOperate.Upd, row);//need to do
        }

        public void QSyncInsertMCustomer(Data.DataContext.AgentContext.GetCustomer_ByRowIDResult mCustomer) {
            ForInsertMCustomer(mCustomer, true);
        }

        public void ForInsertMCustomer(Data.DataContext.AgentContext.GetCustomer_ByRowIDResult mCustomer, bool isSyncFromQLine = false) {
            mCustomer.RowID = GetRowID("mCustomer");
            mCustomer.wCustCName = mCustomer.wCustCName.Trim();
            _agentInfo.SetCustomer(new Data.RequestModels.Agent.SetCustomerRt() {
                bActionType = 'I',
                pCustomerData = new List<Data.DataContext.AgentContext.GetCustomer_ByRowIDResult>() { mCustomer }
            }, ref __errorCode, ref __errMsg);
            GetAgentByCodeInResult _agent = _webApiInfo.GetAgentByCodeIn(mCustomer.wAgentCodeIn).FirstOrDefault();
            //@2014-6-25 Insert mCustomer Sync to other Rolling System
            if (!isSyncFromQLine) {
                _webApiInfo.SynRecToOthLineGrp(new SynRecToOthLineGrpRt() {
                    pCompMainNo = _util.GetCompMainNo(),
                    pTableName = "mCustomer",
                    pRowId = mCustomer.RowID,
                    pActionType = "I",
                    pAgentLineGrp = (_agent != null) ? _agent.wLineGrp : string.Empty,

                }, ref __errorCode, ref __errMsg);
            }

        }

        public void DeleteMCustomer(Data.DataContext.AgentContext.GetCustomer_ByRowIDResult mCustomer) {
            _agentInfo.SetCustomer(new Data.RequestModels.Agent.SetCustomerRt() {
                bActionType = 'D',
                pCustomerData = new List<Data.DataContext.AgentContext.GetCustomer_ByRowIDResult>() { mCustomer }
            }, ref __errorCode, ref __errMsg);
            GetAgentByCodeInResult _agent = _webApiInfo.GetAgentByCodeIn(mCustomer.wAgentCodeIn).FirstOrDefault();
            _webApiInfo.SynRecToOthLineGrp(new SynRecToOthLineGrpRt() {
                pCompMainNo = _util.GetCompMainNo(),
                pTableName = "mCustomer",
                pRowId = mCustomer.RowID,
                pActionType = "D",
                pAgentLineGrp = (_agent != null) ? _agent.wLineGrp : string.Empty,

            }, ref __errorCode, ref __errMsg);

        }

        public Int64 GetRowID(string pTableName) {
            string _fromUO = "N";
            string _fromCRM = "N";
            int _fromIPadCompNo = -1;
            int _fromRollexCompNo = -1;
            if (_util.HttpContextCurrentAppGet("gbFromUO") != null)
                _fromUO = _util.HttpContextCurrentAppGet("gbFromUO").ToString();
            if (_util.HttpContextCurrentAppGet("gbFromCRM") != null)
                _fromCRM = _util.HttpContextCurrentAppGet("gbFromCRM").ToString();
            if (_util.HttpContextCurrentAppGet("gbFromIPadCompNo") != null)
                _fromIPadCompNo = Convert.ToInt32(_util.HttpContextCurrentAppGet("gbFromIPadCompNo"));
            if (_util.HttpContextCurrentAppGet("gbFromRollexCompNo") != null)
                _fromRollexCompNo = Convert.ToInt32(_util.HttpContextCurrentAppGet("gbFromRollexCompNo"));
            Int64 _rowID = 0;
            //ObjectParameter _nextRowId = new ObjectParameter("rtn", typeof(Int64));
            if (_fromUO == "Y") {
                _webApiInfo.spaGetRowID(99, pTableName, 0, ref _rowID);
            } else if (_fromCRM == "Y") {
                _webApiInfo.spaGetRowID(98, pTableName, 0, ref _rowID);
            } else if (_fromIPadCompNo > 0) {
                _webApiInfo.spaGetRowID(_fromIPadCompNo, pTableName, 0, ref _rowID);
            } else if (_fromRollexCompNo > 0) {
                _webApiInfo.spaGetRowID(_fromRollexCompNo, pTableName, 0, ref _rowID);
            } else {
                _webApiInfo.spaGetRowID(_util.GetCompMainNo(), pTableName, 0, ref _rowID);
            }
            //_rowID = Convert.ToInt64(_nextRowId.Value);
            return _rowID;
        }

        public string PostDataToRESTSimple(string endPoint, Dictionary<string, string> paramters, string pApiName = "", Int64? pReferRID = null, bool? pIsNow = true
            , DateTime? pActionDt = null, string pApiLogType = "") {
            //SKIP API TO VLine first
            if (pApiName.StartsWith("v")) return "";

            string _responseStr = string.Empty;
            var populatedEndPoint = CreateFormattedPostRequest(paramters);
            byte[] bytes = Encoding.UTF8.GetBytes(populatedEndPoint);
            int _timeout = 5000;
            string _isLive = "";

            int.TryParse(SysUtil.GetWebConfigValue("smsTimeOut"), out _timeout);
            _isLive = SysUtil.GetWebConfigValue("IsLive");

            if ((pIsNow ?? false) && _isLive == "Y") {
                try {
                    HttpWebRequest _request = CreateWebRequest(endPoint, bytes.Length);
                    _request.Timeout = _timeout;
                    if (endPoint.StartsWith("https")) {
                        ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                        ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                        _request.ProtocolVersion = HttpVersion.Version10;
                    }
                    using (var requestStream = _request.GetRequestStream()) {
                        requestStream.Write(bytes, 0, bytes.Length);
                    }

                    HttpWebResponse _response = (HttpWebResponse)_request.GetResponse();
                    _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
                } catch (Exception ex) {
                    _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
                }
            }

            Data.RequestModels.Base.WriteApiLogRt _log = new Data.RequestModels.Base.WriteApiLogRt() {
                pCompNo = _util.GetCompMainNo(),
                pApiName = pApiName,
                pQueryStr = endPoint,
                pPostData = populatedEndPoint.ToString(),
                pTranType = "O",
                pSrc = "Rollex",
                pResponse = String.Empty,
                pReferRID = pReferRID,
                pStatus = ((pIsNow ?? false) || _isLive != "Y") ? "C" : "O",
                pActionDt = pActionDt,
                pType = pApiLogType,
                pFailCnt = 0
            };

            __baseInfo.WriteApiLog(_log, ref __errorCode, ref __errMsg);
            return _responseStr;
        }

        public string PostDataImmediately(string pEndPointKey, Dictionary<string, string> pParameters) {
            string _endPoint = SysUtil.GetWebConfigValue(pEndPointKey);
            string _responseStr = string.Empty;
            var populatedEndPoint = CreateFormattedPostRequest(pParameters);
            byte[] bytes = Encoding.UTF8.GetBytes(populatedEndPoint);
            int _timeout = 5000;

            try {
                HttpWebRequest _request = CreateWebRequest(_endPoint, bytes.Length);
                _request.Timeout = _timeout;
                if (_endPoint.StartsWith("https")) {
                    ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                    _request.ProtocolVersion = HttpVersion.Version10;
                }
                using (var requestStream = _request.GetRequestStream()) {
                    requestStream.Write(bytes, 0, bytes.Length);
                }

                HttpWebResponse _response = (HttpWebResponse)_request.GetResponse();
                _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
            } catch (Exception ex) {
                _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
            }

            return _responseStr;
        }

        private HttpWebRequest CreateWebRequest(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.ContentLength = contentLength;
            request.ContentType = "application/x-www-form-urlencoded";
            request.KeepAlive = true;
            request.Timeout = 5000;

            return request;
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

        #region "VLine for sync Agent"
        public ApiVLineReturnData Process_ApiAgentFromVLine(ApiAgent pApiAgent, string pUpAgentCode) {
            ApiVLineReturnData _rtn = new ApiVLineReturnData { acsid = "", acsAuthCode = "", Msg = "Success" };
            try {
                //未完成 差simon處理部份
                RollsMary.Data.Infos.Settlement.SettlementInfo _settleInfo = new RollsMary.Data.Infos.Settlement.SettlementInfo();

                bool _isNew = false;
                GetAgent_ForCaliApiResult _agent = null;
                //GetAgent_ForCaliApiResult _upAgent = null;

                //_upAgent = _wcf.ObjectContext.mAgent.Where(a => a.wAgentCode == pUpAgentCode).FirstOrDefault();
                var _upAgent = _webApiInfo.GetAgentByAgentCode_ForApi(pUpAgentCode).FirstOrDefault();
                if (_upAgent == null) {
                    string _errMsg = string.Format("upAgentCode: \"{0}\" is not exist in suncity", pUpAgentCode);
                    throw new Exception(_errMsg);
                }

                if (pApiAgent.RowID > 0) {
                    _agent = _webApiInfo.GetAgent_ForCaliApi(
                       new GetAgent_ForCaliApiRt() {
                           pAgentCode = pApiAgent.wAgentCode,
                           pImportRid = pApiAgent.RowID,
                       }, ref __errMsg).FirstOrDefault();

                }
                if (_agent == null) {
                    _agent = _webApiInfo.GetAgent_ForCaliApi(
                       new GetAgent_ForCaliApiRt() {
                           pAgentCode = pApiAgent.wAgentCode,
                           pType = pApiAgent.wType,
                           pImportRid = null,
                       }, ref __errMsg).FirstOrDefault();
                }

                if (_agent == null) {
                    //insert
                    _isNew = true;
                    _agent = new GetAgent_ForCaliApiResult { RowID = 0, wAccountType = pApiAgent.wAccountType, wImportRid = pApiAgent.RowID };
                    pApiAgent.wAgentCodeIn = "0"; //Cant copy null to _Agent
                    pApiAgent.wCageCodeIn = "1000000001";
                    pApiAgent.wUpdBy = 1000000000;//System Create
                    pApiAgent.wAgentLevel = (((_upAgent != null) ? _upAgent.wAgentLevel : 0) + 1).ToString();
                    pApiAgent.wStoreLock = "N";
                    pApiAgent.wStoreNoInt = "N";
                    pApiAgent.wStoreNegative = "N";
                    pApiAgent.wUpdDt = DateTime.Now;
                    pApiAgent.RowID = 0;
                    pApiAgent.wCompNo = 10;
                    pApiAgent.wUpLvlAgentCodeIn = (_upAgent != null) ? _upAgent.wAgentCodeIn : string.Empty;

                    SysUtil.CopyClassProperties(pApiAgent, _agent);

                    _util.HttpContextCurrentAppSet("gbFromRollexCompNo", 10);

                    _agentInfo.QLineSyncInsertMAgent(new SetAgentRt() {
                        pAgentLstData = new List<Data.DataContext.AgentContext.GetAgent_ByKeyResult>() { _agent.CastWithPropertyNames<Data.DataContext.AgentContext.GetAgent_ByKeyResult>() },
                        bMainCompNo = _util.GetCompMainNo()
                    }, ref __errorCode, ref __errMsg);
                    //ForInsertMAgent(_agent, true);
                } else {
                    //Update Agent 
                    if (_agent.wType != pApiAgent.wType) {
                        string _errMsg = string.Format("suncity Type={0} Not match Cali={1}", _agent.wType, pApiAgent.wType);
                        throw new Exception(_errMsg);
                    } else if (_agent.wLineGrp != "V") {
                        string _errMsg = string.Format("Update Failed, Agent in suncity LineGrp={0} Not match V Line.", _agent.wLineGrp);
                        throw new Exception(_errMsg);
                    }

                    _util.HttpContextCurrentAppSet("gbFromRollexCompNo", _agent.wCompNo);
                    _agent.wCName = pApiAgent.wCName;
                    _agent.wEName = pApiAgent.wEName;
                    _agent.wSex = (pApiAgent.wSex ?? "").FirstOrDefault();
                    _agent.wTel = pApiAgent.wTel;
                    _agent.wTelSMS = pApiAgent.wTelSMS;
                    _agent.wTelSMS_IOU = pApiAgent.wTelSMS_IOU;
                    _agent.wTelSMS_Roll = pApiAgent.wTelSMS_Roll;
                    _agent.wIDNo = pApiAgent.wIDNo;
                    _agent.wNationality = pApiAgent.wNationality;
                    _agent.wLang1 = pApiAgent.wLang1;
                    _agent.wCreateDate = pApiAgent.wCreateDate;
                    _agent.wStatus = (pApiAgent.wStatus ?? "").FirstOrDefault();
                    if (_agent.wImportRid == null) {
                        _agent.wImportRid = pApiAgent.RowID;
                    }
                    if (pApiAgent.SyncType != AgentSyncType.PhotoOnly.ToString()) {
                        _agentInfo.QLineSyncUpdateMagent(new SetAgentRt() {
                            pAgentLstData = new List<Data.DataContext.AgentContext.GetAgent_ByKeyResult>() { _agent.CastWithPropertyNames<Data.DataContext.AgentContext.GetAgent_ByKeyResult>() },
                            bMainCompNo = _util.GetCompMainNo(),
                            bActionType = 'U'
                        }, ref __errorCode, ref __errMsg);
                    }
                }
                if (__errMsg != "OK") {
                    throw new Exception(__errMsg);
                }
                if (_agent != null) {
                    SaveAgentPhoto(_agent, pApiAgent);
                }

                _rtn.Code = "0";
                _rtn.acsid = _agent.RowID.ToString();
                _rtn.acsAuthCode = _agent.wAgentCode;
                return _rtn;


            } catch (Exception ex) {
                _rtn.Code = "-1";
                _rtn.Msg = SysUtil.GetErrorMsg(ex);
                SysUtil.WriteWcfErrorLog(ex, "SYNC_DATA_Q", JsonConvert.SerializeObject(pApiAgent));
            }
            return _rtn;
        }
        #endregion "CaliApi for sync Agent from cali to Rollex"
    }
}