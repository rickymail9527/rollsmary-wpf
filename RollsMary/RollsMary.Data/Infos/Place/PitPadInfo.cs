using AcsFabric.Data.Helper;
using RollsMary.Data.Api.RequestModels;
using RollsMary.Data.Api.ResponseModels;
using RollsMary.Data.DataContext.PitPadContext;
using RollsMary.Data.RequestModels.PitPad;
using RollsMary.Share;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.DirectoryServices;
using System.DirectoryServices.AccountManagement;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Place {
    public class PitPadInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private string SUNERPconnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        private string SUNERPconnectionString_rpt = RollsMary.Data.Properties.Settings.Default.SUNERPRptConnectionString;
        private string connectionString_MainDB = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString_MainDB;


        public List<GetCheckActionAuthorityResult> GetCheckActionAuthority(GetCheckActionAuthorityRt pRt, ref string pMsg) {
            List<GetCheckActionAuthorityResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Share.Resources.Lang.wSalt;
                    pRt.pActionCode = string.IsNullOrEmpty(pRt.pActionCode) ? "" : _symCrpt.Encrypt(pRt.pActionCode);
                    pRt.pUserDefActionCode = string.IsNullOrEmpty(pRt.pUserDefActionCode) ? "" : _symCrpt.Encrypt(pRt.pUserDefActionCode);

                    _symCrpt.Salt = Share.Resources.Lang.wSaltStaffCard;
                    pRt.pCardActionCode = string.IsNullOrEmpty(pRt.pCardActionCode) ? "" : _symCrpt.Encrypt(pRt.pCardActionCode);

                    _rtnList = _dc.GetCheckActionAuthority(pRt.pFunctionCd, pRt.pActionCode, pRt.pCardActionCode, pRt.pUserDefActionCode, pRt.pActionType, pRt.pUpd, pRt.pShift, pRt.pLineGrp, pRt.pCompNo, pRt.pCageCodeIn, pRt.pAuth, pRt.pMachineName, pRt.pActionAgentCodeIn, pRt.pLoginID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFloorPlanResult> GetFloorPlan(GetFloorPlanRt pRt, ref string pMsg) {
            List<GetFloorPlanResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    //Update @2017-2-14 
                    //pRt.pIsShowCustInTable = true， For Rollback處理load 客人List果part有d慢的問題
                    //IPAD要用 1月19日的ver. + B數改為B, B數編號改為編號 + 備註分行  要等聽日 or 後日update完Live先重新上返 
                    pRt.pIsShowCustInTable = true; //要等聽日 or 後日update完Live后再去掉這句.
                    _rtnList = _dc.GetFloorPlan(pRt.pCompNo, pRt.pCageCodeIn, pRt.pType, pRt.pSeatType, pRt.pIsShowCustNoIn, pRt.pIsShowCustInTable, pRt.pIsShowCustInLobby, pRt.pIsShowPlaceSeat, pRt.pTableCodeIn, pRt.pRoomCName, pRt.pLineGrp, pRt.pPlaceExcludeLineGrp, pRt.pFollowStaffRid, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSysTableResult> GetSysTable(ref string pMsg) {
            List<GetSysTableResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _rtnList = _dc.GetSysTable().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetSysTable", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetLookUpResult> GetLookUp(ref string pMsg) {
            List<GetLookUpResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _rtnList = _dc.GetLookUp().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetLookUp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool GetSuncityGrpEmployeeID(String pUserWindowLoginId, ref string pRtnEmployeeID) {
            string _ldapAcc = "ldapreadersvc3";
            string _ldapPw = "P@ssw0rdSCG!d@p";
            string _errorMessage = string.Empty;
            try {
                DirectoryEntry _ldapConnection = new DirectoryEntry("LDAP://10.1.100.11", _ldapAcc, _ldapPw);

                DirectorySearcher _directorySearch = new DirectorySearcher(_ldapConnection);
                _directorySearch.Filter = "(&(objectClass=user)(SAMAccountName=" + pUserWindowLoginId + "*))";
                SearchResult _results = _directorySearch.FindOne();

                if (_results != null) {
                    PrincipalContext _ctx = new PrincipalContext(ContextType.Domain, "SUNCITY-GROUP.COM", _ldapAcc, _ldapPw);
                    UserPrincipal _user = UserPrincipal.FindByIdentity(_ctx, pUserWindowLoginId);

                    pRtnEmployeeID = _user.EmployeeId;

                    try {
                        DirectoryEntry _result = (DirectoryEntry)_user.GetUnderlyingObject();
                        int _uac = (int)_result.Properties["useraccountcontrol"].Value;
                        bool _isAccountEnabled = !Convert.ToBoolean(_uac & 2);

                        if (_isAccountEnabled == true) {
                            pRtnEmployeeID = _user.EmployeeId;
                        } else {
                            _errorMessage = "USER_DISABLED_IN_AD";
                        }
                    } catch (Exception ex) {
                        _errorMessage = ex.Message.ToString();
                    }
                } else {
                    _errorMessage = "USER_NOT_FOUND_IN_AD";
                }
            } catch (System.DirectoryServices.DirectoryServicesCOMException ex) {
                _errorMessage = ex.Message.ToString();
            }

            return string.IsNullOrEmpty(_errorMessage);
        }


        public ProcessLogin_PitPadResult ProcessLogin(UserLoginRt pRt, ref string pMsg) {
            List<ProcessLogin_PitPadResult> _rtnList = null;
            int? _rtn = -1;

            if (pRt.pDomain.ToLower() == "suncity-group") {
                string _scEmployeeID = string.Empty;
                if (GetSuncityGrpEmployeeID(pRt.pUser, ref _scEmployeeID)) {
                    pRt.pUser = _scEmployeeID;
                }
            }

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _rtnList = _dc.ProcessLogin_PitPad(pRt.pUser, AcsUtils.SHA1(pRt.pPassword), pRt.pCompNo, pRt.pDomain, /*pRt.pDomainGuid,*/ ref _rtn, ref pMsg).ToList();
                }
                if (_rtn == 0) {
                    pMsg = "OK";
                }
                return _rtnList.FirstOrDefault();
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByCategoryTypeResult> GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt, ref string pMsg) {
            List<GetDocumentByCategoryTypeResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetDocumentByCategoryType(pRt.pRefRID, pRt.pCategory, pRt.pType, pRt.pSizeType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetFloorPlanSeat(SetFloorPlanSeatRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;

                    if (pRt.pLst == null || pRt.pLst.Count() <= 0)
                        return pMsg;

                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetFloorPlanSeat(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetFloorPlanSeat", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustWinLoss_PLACEResult> GetCustWinLoss(GetCustWinLossRt pRt, ref string pMsg) {
            List<GetCustWinLoss_PLACEResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustWinLoss_PLACE(pRt.pLineGrp, pRt.pRowID, pRt.pCurrCode, pRt.bPageSize, pRt.bPageNum).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetLoginInfoResult GetLoginInfo(GetLoginInfoRt pRt, ref string pMsg) {
            GetLoginInfoResult _rtn = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _rtn = _dc.GetLoginInfo(pRt.wCompMainNo, pRt.wCageMainCodeIn, pRt.wCompNo, pRt.wCageCodeIn, pRt.wLineGrp, pRt.wAdj_Date, pRt.wAdj_Shift, pRt.wUsrRid).FirstOrDefault();
                }

                if (!string.IsNullOrEmpty(_rtn.wActionCode)) {
                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Share.Resources.Lang.wSalt;
                    _rtn.wActionCode = _symCrpt.Decrypt(_rtn.wActionCode);
                }

                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetLoginInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompTableResult> GetCompTable(GetCompTableRt pRt, ref string pMsg) {
            List<GetCompTableResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompTable(pRt.pCompNo, pRt.bCageCodeIn, pRt.pStatus, pRt.bPageSize, pRt.bPageNum).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCurrListResult> GetCurrList(GetCurrListRt pRt, ref string pMsg) {
            List<GetCurrListResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    //pRt.pToCurrCode = (string.IsNullOrEmpty(pRt.pToCurrCode)) ? "HKD" : (pRt.pToCurrCode == "*") ? "" : pRt.pToCurrCode;
                    _rtnList = _dc.GetCurrList(pRt.pCurrCode, pRt.pToCurrCode, pRt.pYearMth, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetChipResult> GetChip(GetChipListRt pRt, ref string pMsg) {
            List<GetChipResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _rtnList = _dc.GetChip(pRt.pCompNo, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUByRollTranNo_PLACEResult> GetIOUByRollTranNo_PLACE(GetIOUByRollTranNo_PLACERt pRt, ref string pMsg) {
            List<GetIOUByRollTranNo_PLACEResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUByRollTranNo_PLACE(pRt.pRollTranNo).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBPlayTranDtl_PLACEResult> GetBPlayTranDtl(GetBPlayTranDtlRt pRt, ref string pMsg) {
            List<GetBPlayTranDtl_PLACEResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBPlayTranDtl_PLACE(pRt.pAgentCodeIn, pRt.pBPlayTranRefNo, pRt.bPageSize, pRt.bPageNum).ToList();
                    //_rtnList = _dc.GetBPlayTranDtl(0,pRt.pAgentCodeIn, pRt.pBPlayTranRefNo,null,null,null,null,null, pRt.bPageSize, pRt.bPageNum).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBPlayTranAgent_PLACEResult> GetBPlayTranAgent(GetBPlayTranAgentRt pRt, ref string pMsg) {
            List<GetBPlayTranAgent_PLACEResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBPlayTranAgent_PLACE(pRt.pAgentCodeIn, pRt.pTranRID).ToList();
                    //_rtnList = _dc.GetBPlayTranAgent(pRt.pTranRID).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomer_UserControlResult> GetCustomer_UserControl(GetCustomerUCRt pRt, ref string pMsg) {
            List<GetCustomer_UserControlResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCustomer_UserControl(pRt.pAgentCodeIn, pRt.pGroup, pRt.pRollTranNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("BaseInfo.GetCustomer_UserControl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustWinLossRemarkResult> GetCustWinLossRemark(GetCustWinLossRemarkRt pRt, ref string pMsg) {
            List<GetCustWinLossRemarkResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustWinLossRemark(pRt.pTranRID, pRt.bPageSize, pRt.bPageNum).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomer_PLACEResult> GetCustomer(GetCustomerRt pRt, ref string pMsg) {
            List<GetCustomer_PLACEResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomer_PLACE(pRt.pAgentCodeIn, pRt.pRollTranNo, pRt.pCustName, pRt.pGroup, pRt.pStatus).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustWinLoss(SetCustWinLossRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            GetCustWinLossTranForLiveGameMemberResult _orgCustWinLossTranResult = null;
            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            pRt.pData.wCageCodeIn = pRt.bCageCodeIn;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    if (pRt.pData.RowID > 0 && pRt.pData.wAdmissionID > 0) {
                        _orgCustWinLossTranResult = _dc.GetCustWinLossTranForLiveGameMember(pRt.pData.RowID).FirstOrDefault();
                    }

                    pRt.pData.wOccupiedTable = pRt.pData.wOccupiedTable == char.MinValue ? 'N' : pRt.pData.wOccupiedTable;
                    pRt.pData.wIsCertification = pRt.pData.wIsCertification == char.MinValue ? 'N' : pRt.pData.wIsCertification;
                    List<Share.Models.CustWinLossModel> _lst = new List<Share.Models.CustWinLossModel>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.CustWinLossModel>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    SetWinLoss_PLACEResult _rslt = _dc.SetWinLoss_PLACE(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault();


                    if (_rslt != null) {
                        _rtnRowId = _rslt.wCustWinLossRowID;
                        try {//如果call api失敗之後不要影響原先的操作
                            string _isEnableSCMv3 = _dc.GetSysTable().Where(w => w.wItemCode == "IS_ENABLE_SCMV3").Select(s => s.wValue).FirstOrDefault();
                            if (_isEnableSCMv3 == "Y") {//R#56132, OP#25532，[UI]如果SCMv3 flag on了，要改成手動輸入入場編號，不自動生成
                                string _SCMEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();
                                GetCustWinLossTranForLiveGameMemberResult _newCustWinLossTranResult = _dc.GetCustWinLossTranForLiveGameMember(_rtnRowId).FirstOrDefault();
                                if (_newCustWinLossTranResult != null && _newCustWinLossTranResult.wAdmissionID > 0 && (_orgCustWinLossTranResult == null || _orgCustWinLossTranResult.wAdmissionID != _newCustWinLossTranResult.wAdmissionID)) {
                                    //R#56133,OP#25532,[UI] 輸入完成後需要CALL OUT SCM API "/api/v3/common/livegameMember"
                                    LiveGameMemberRt _rt = new LiveGameMemberRt();
                                    _rt.memberLogin = _newCustWinLossTranResult.wTelbCustomerID;
                                    _rt.memberExternalId = _newCustWinLossTranResult.wCustomerRid ?? 0;
                                    _rt.memberName = _newCustWinLossTranResult.wCustCName;
                                    _rt.zoneCd = _newCustWinLossTranResult.wZoneCD;
                                    _rt.agentLogin = string.IsNullOrEmpty(_newCustWinLossTranResult.wAgentCode_Old) ? _newCustWinLossTranResult.wAgentCode : _newCustWinLossTranResult.wAgentCode_Old;
                                    _rt.agentExternalId = _newCustWinLossTranResult.wAgentCodeIn;
                                    _rt.agentName = _newCustWinLossTranResult.wAgentCName;
                                    _rt.admissionId = _newCustWinLossTranResult.wAdmissionID ?? 0;


                                    bool _rtn = Utils.CallApi(_SCMEndPoint, "/api/v3/common/livegameMember", _rt, 5000, Utils.CallApiMethod.PUT);
                                }
                            } else {
                                if (pRt.bActionType == 'I') {//OP#24349, 海外場館現場路址機
                                    int? _apiErrCode = 0;
                                    string _apiMsg = string.Empty;
                                    string _gameAdmissionEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "CREATE_LIVE_GAME_ADMISSION_URL").Select(s => s.wValue).FirstOrDefault();
                                    GetCustWinLossTranForCreateLiveGameAdmissionResult _custWinLossTranResult = _dc.GetCustWinLossTranForCreateLiveGameAdmission(_rtnRowId).FirstOrDefault();
                                    //SUNERP.dbo.TelebetCompSet有ZoneCd才需要獲取入場編號
                                    if (_custWinLossTranResult != null && !string.IsNullOrEmpty(_gameAdmissionEndPoint) && !string.IsNullOrEmpty(_custWinLossTranResult.wZoneCD)) {
                                        CreateLiveGameAdmissionRt _rt = new CreateLiveGameAdmissionRt();
                                        _rt.agentExternalId = _custWinLossTranResult.wAgentCodeIn;
                                        _rt.agentLogin = string.IsNullOrEmpty(_custWinLossTranResult.wAgentCode_Old) ? _custWinLossTranResult.wAgentCode : _custWinLossTranResult.wAgentCode_Old;
                                        _rt.agentName = _custWinLossTranResult.wAgentCName;
                                        _rt.memberExternalId = _custWinLossTranResult.wCustomerRid ?? 0;
                                        _rt.memberName = _custWinLossTranResult.wCustCName;
                                        _rt.referenceId = _custWinLossTranResult.RowID;
                                        _rt.zoneCd = _custWinLossTranResult.wZoneCD;

                                        CreateLiveGameAdmissionRp _rtn = Utils.CallApi<CreateLiveGameAdmissionRp>(_gameAdmissionEndPoint, "/api/Rollex/CreateLiveGameAdmission", _rt);
                                        if (_rtn != null && _rtn.admissionId > 0) {
                                            _dc.SetCustWinLossTranAdmissionID(_custWinLossTranResult.RowID, _rtn.admissionId, 0, ref _apiErrCode, ref _apiMsg);
                                        }
                                    }
                                }
                            }
                        } catch (Exception _ex) {

                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "" : pMsg;

                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustWinLossStaffResult> GetCustWinLossStaff(GetCustWinLossStaffRt pRt, ref string pMsg) {
            List<GetCustWinLossStaffResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustWinLossStaff(pRt.pCustWinLossTranRID, pRt.pOperateTranDtlRID).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCustWinLossStaffResult> SetCustWinLossStaff(SetCustWinLossStaffRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }
            List<SetCustWinLossStaffResult> rtnLst = new List<SetCustWinLossStaffResult>();
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetCustWinLossStaffResult> _lst = new List<GetCustWinLossStaffResult>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCustWinLossStaffResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    SetCustWinLossStaffResult _rslt = _dc.SetCustWinLossStaff(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref _rtnRowId, ref pErrCode, ref pMsg).FirstOrDefault();
                    rtnLst.Add(_rslt);
                    if (_rslt != null)
                        _rtnRowId = _rslt.RowID;
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "" : pMsg;

                //return _rtnRowId ?? -1;
                return rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranInForPlaceByCageResult> GetRollTranInForPlaceByCage(GetRollTranInForPlaceByCageRt pRt, ref string pMsg) {
            List<GetRollTranInForPlaceByCageResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    GetPlaceExcludeLineGrpResult _elg = _dc.GetPlaceExcludeLineGrp(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, "").FirstOrDefault();
                    string _elgStr = _elg == null ? "" : _elg.wPlaceExcludeLineGrp ?? "";

                    _rtnList = _dc.GetRollTranInForPlaceByCage(pRt.pCompNo, pRt.pCageCodeIn, pRt.pLineGrp, _elgStr, pRt.pShowOffline, pRt.pDate, pRt.pRowID, pRt.bPageSize, pRt.bPageNum).OrderBy(q => q.wPlaceCount).ThenByDescending(q => q.wUpdDt).ThenBy(q => q.RowID).ThenBy(q => q.wSort1).ThenBy(q => q.wSort2).ThenBy(q => q.wSort3).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompany_UserControlResult> GetCompany_UserControl(ref string pMsg) {
            List<GetCompany_UserControlResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _rtnList = _dc.GetCompany_UserControl().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetCompany_UserControl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPlaceShiftResult> GetPlaceShift(GetPlaceShiftRt pRt, ref string pMsg) {
            List<GetPlaceShiftResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPlaceShift(pRt.pCompNo, pRt.bCageCodeIn, pRt.bPageSize, pRt.bPageNum).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRemark_PLACEResult> GetRemark(GetRemarkRt pRt, ref string pMsg) {
            List<GetRemark_PLACEResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRemark_PLACE(pRt.pCustWinLossTranRID, pRt.pRemarkType, pRt.pInputType, pRt.bPageSize, pRt.bPageNum).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetRemark(SetRemarkRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetRemark_PLACEResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCustWinLossRemark(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "" : pMsg;
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRemark", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustWinLossTranByCustomerResult> GetCustWinLossTranByCustomer(GetCustWinLossTranByCustomerRt pRt, ref string pMsg) {
            List<GetCustWinLossTranByCustomerResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustWinLossTranByCustomer(pRt.pRowID, pRt.pCustomerRid, pRt.pRollTranNo).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTable_MaroonResult> GetTable_Maroon(GetTable_MaroonRt pRt, ref string pMsg) {
            List<GetTable_MaroonResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                    _rtnList = _dc.GetTable_Maroon(pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// 版面:IPad抄錶
        /// Remark: 抄錶上面的戶口,佔成,本金等信息
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public GetCustWinLossReadingInfoResult GetCustWinLossReadingInfo(GetCustWinLossReadingInfoRt pRt, ref string pMsg) {
            GetCustWinLossReadingInfoResult _rtn = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _rtn = _dc.GetCustWinLossReadingInfo(pRt.pCustWinLossTranRID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// 版面：Ipad抄表List
        /// </summary>
        public List<GetCustWinLossReadingResult> GetCustWinLossReading(GetCustWinLossReadingRt pRt, ref string pMsg) {
            List<GetCustWinLossReadingResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _rtnList = _dc.GetCustWinLossReading(pRt.pCustWinLossTranRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustWinLossReading(SetCustWinLossReadingRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            if (pRt == null || pRt.pLst == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _xml = null;
                    string _xmlStr = Transform.ToXML<GetCustWinLossReadingResult>(pRt.pLst).InnerXml;
                    _xml = XElement.Parse(_xmlStr);
                    _dc.SetCustWinLossReading(_xml, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'N', ref _rtnRowId, ref pErrCode, ref pMsg);

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustWinLossTranForTable(SetCustWinLossTranForTableRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetCustWinLossTranForTable(pRt.pWinLossRowID, pRt.pRollTranID, pRt.pTableCodeIn, pRt.pSeatId, pRt.pSeatType, pRt.pLineGrp, pRt.pUpdBy, pRt.bMainCompNo, ref pErrCode, ref pMsg);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustWinLossTableStaff(SetCustWinLossTableStaffRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCustWinLossTableStaffModel>(pRt._pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCustWinLossTableStaff(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref _rtnRowID, ref pErrCode, ref pMsg);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowID ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustWinLossTableStaff_ShifCut(SetCustWinLossTableStaff_ShifCutRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCustWinLossTableStaffModel>(pRt._pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCustWinLossTableStaff_ShifCut(pXML, pRt.bMainCompNo, ref pErrCode, ref pMsg);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowID ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustWinLossTableStaff_ShifCutResult> GetCustWinLossTableStaff_ShifCut(GetCustWinLossTableStaff_ShifCutRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetCustWinLossTableStaff_ShifCutResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(SUNERPconnectionString)) {
                    _rtnList = _dc.GetCustWinLossTableStaff_ShifCut(pRt.pFollowBy, pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }

                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustWinLossTableStaff_ShifCut", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustWinLossIPadTableAmtResult> GetCustWinLossIPadTableAmt(GetCustWinLossIPadTableAmtRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetCustWinLossIPadTableAmtResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _rtnList = _dc.GetCustWinLossIPadTableAmt(pRt.pFollowBy, pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }

                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustWinLossIPadTableAmt", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRemark_InReading_PLACEResult> GetRemark_InReading_PLACE(GetRemark_InReading_PLACERt pRt, ref string pMsg) {
            List<GetRemark_InReading_PLACEResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRemark_InReading_PLACE(pRt.pCustWinLossTranRID, pRt.pRemarkType, pRt.bPageSize, pRt.bPageNum).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentByAgentCode_UserControlResult GetAgentByAgentCodeUC(GetAgentByAgentCodeUCRt pRt, ref string pMsg) {
            GetAgentByAgentCode_UserControlResult _rtn = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetAgentByAgentCode_UserControl(pRt.pLineGrp, pRt.pAgentCode, pRt.pAgentCodeIn, pRt.bMainCompNo,
                            pRt.pUserRid, pRt.pIncludeTerminate, pRt.pLocation).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByAgentCodeUC", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetQuickTranRequestByRowIDResult> GetQuickTranRequestByRowID(long pRowID, ref string pMsg) {
            List<GetQuickTranRequestByRowIDResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetQuickTranRequestByRowID(pRowID).ToList();
                }

                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetQuickTranRequestByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetQuickTranRequestByStaffResult> GetQuickTranRequestByStaff(long pFollowStaffId, int pCompNo, string pDeviceUID, ref string pMsg) {
            List<GetQuickTranRequestByStaffResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _rtnList = _dc.GetQuickTranRequestByStaff(pFollowStaffId, pCompNo, pDeviceUID).ToList();
                }

                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetQuickTranRequestByStaff", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetUserEnquiryLogResult> SetUserEnquiryLog(SetUserEnquiryLogRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetUserEnquiryLogResult> _rtnLst = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_MainDB)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.UserEnquiryLogModel>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetUserEnquiryLog(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetQuickTranRequest(SetQuickTranRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                SetQuickTranRequestResult _rtn;
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetQuickTranRequestByStaffResult> list = new List<GetQuickTranRequestByStaffResult>();
                    XElement pXML = null;
                    string _pXMLStr = null;
                    //快速交數請求，獲取目標用戶登錄的所有ipad UID
                    if (pRt.pLst != null && pRt.pLst.Count == 1 && pRt.pLst[0].wAction == "REQUEST" && pRt.pLst[0].wCustWinLossTranRID > 0) {
                        List<GetLoginUserByCompNoResult> _loginUsrLstR = _dc.GetLoginUserByCompNo(pRt.bMainCompNo).ToList();
                        var obj = pRt.pLst[0];
                        foreach (var item in _loginUsrLstR.Where(x => x.wUserRID == pRt.pLst[0].wToFollowBy && x.wDeviceUID != "")) {
                            list.Add(new GetQuickTranRequestByStaffResult() {
                                RowID = 0,
                                wCustWinLossTranRID = obj.wCustWinLossTranRID,
                                wFromFollowBy = obj.wFromFollowBy,
                                wFromTableCodeIn = obj.wFromTableCodeIn,
                                wFromSeatID = obj.wFromSeatID,
                                wFromDeviceUID = obj.wFromDeviceUID,
                                wToFollowBy = obj.wToFollowBy,
                                wToTableCodeIn = obj.wToTableCodeIn,
                                wToSeatID = obj.wToSeatID,
                                wToDeviceUID = item.wDeviceUID,
                                wAction = obj.wAction,
                                wCompNo = obj.wCompNo,
                                wSeatType = obj.wSeatType,
                                wUpdBy = obj.wUpdBy
                            });
                        }
                        //跟單人最近兩天沒有登錄
                        if (list.Count == 0) {
                            //該跟單人最近兩天未有登錄ipad記錄, 無法做出回應
                            throw new Exception("NO_LOGIN_DEVICE");
                        }

                    } else {
                        list.AddRange(pRt.pLst);
                    }

                    _pXMLStr = Transform.ToXML<GetQuickTranRequestByStaffResult>(list).InnerXml;

                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetQuickTranRequest(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault();

                    //快速交數確認,通知用戶
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && pRt.pLst != null && pRt.pLst.Count > 0 && (pRt.pLst[0].wAction == "CONFIRM") && pRt.pLst[0].wCustWinLossTranRID > 0) {

                        long fromid = pRt.pLst[0].wFromFollowBy;
                        long toid = pRt.pLst[0].wToFollowBy;
                        string fromDeviceUID = pRt.pLst[0].wFromDeviceUID;
                        string toDeviceUID = pRt.pLst[0].wToDeviceUID;

                        List<GetQuickTranRequestByStaffResult> _getQuickTranRequestByStaff = new List<GetQuickTranRequestByStaffResult>();
                        List<GetLoginUserByCompNoResult> _loginUsrLst = _dc.GetLoginUserByCompNo(pRt.bMainCompNo).ToList();
                        _loginUsrLst.RemoveAll((x) => {
                            return (x.wUserRID == toid && x.wDeviceUID == toDeviceUID) || (x.wUserRID == fromid && x.wDeviceUID == fromDeviceUID);
                        });
                        _loginUsrLst.ForEach(r => _getQuickTranRequestByStaff.Add(new GetQuickTranRequestByStaffResult() {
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
                            wFromDeviceUID = toDeviceUID,//the ipad where ac comfirm quick tran
                            wToDeviceUID = r.wDeviceUID,
                            wUpdBy = toid
                        }));

                        pXML = null;
                        _pXMLStr = Transform.ToXML<GetQuickTranRequestByStaffResult>(_getQuickTranRequestByStaff).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        var _rtn2 = _dc.SetQuickTranRequest(pXML, 'I', pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault();
                    }
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        _rtnRowID = _rtn.RowID;
                        pMsg = "OK";
                    }

                }
                return _rtnRowID ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// 根據sp名和參數調用sp
        /// </summary>
        /// <param name="spName"></param>
        /// <param name="param"></param>
        /// <returns></returns>
        public SUNCRM_GetAgentResult GetAgentBySPNameAndParam(string spName, string[] param, ref string pMsg) {
            SUNCRM_GetAgentResult _rtnList = new SUNCRM_GetAgentResult();
            string errMsg = "";
            int? errCode = 0;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = 180;
                    switch (spName) {
                        //top bar所需sp
                        case "SUNCRM_GetAgentProfile":
                            _rtnList.Profile = _dc.SUNCRM_GetAgentProfile(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentFollow":
                            _rtnList.Follow = _dc.SUNCRM_GetAgentFollow(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentType_tags":
                            _rtnList.Type_tags = _dc.SUNCRM_GetAgentType_tags(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentImage":
                            _rtnList.Image = _dc.SUNCRM_GetAgentImage(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentPerformance_Rolling":
                        case "SUNCRM_GetAgentPerformance":
                            _rtnList.Performance = _dc.SUNCRM_GetAgentPerformance(param[0]).ToList();
                            _rtnList.Performance_Rolling = _dc.SUNCRM_GetAgentPerformance_Rolling(param[0], _rtnList.Performance.FirstOrDefault()?.wAgentTypeAP).ToList();
                            break;
                        case "SUNCRM_GetAgentCredit":
                            _rtnList.Credit = _dc.SUNCRM_GetAgentCredit(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentCredit_tags":
                            _rtnList.Credit_tags = _dc.SUNCRM_GetAgentCredit_tags(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentCheckIn":
                            _rtnList.CheckIn = _dc.SUNCRM_GetAgentCheckIn(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentCheckIn_tags":
                            using (Place_PitPadDataContext _dc_sunerp = new Place_PitPadDataContext(SUNERPconnectionString)) {
                                _rtnList.CheckIn_tags = _dc_sunerp.SUNCRM_GetAgentCheckIn_tags(param[0]).ToList();
                            }
                            break;
                        case "SUNCRM_GetAgentGamingProducts":
                            _rtnList.GamingProducts = _dc.SUNCRM_GetAgentGamingProducts(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentWinLossDtl":
                            _rtnList.WinLossDtl = _dc.SUNCRM_GetAgentWinLossDtl(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentLastActivity": //right也需要
                            using (Place_PitPadDataContext _dc_sunerp = new Place_PitPadDataContext(SUNERPconnectionString)) {
                                _rtnList.LastActivity = _dc_sunerp.SUNCRM_GetAgentLastActivity(param[0]).ToList();
                            }
                            break;

                        //right bar所需sp
                        case "SUNCRM_GetAgentExpenses":
                            _rtnList.Expenses = _dc.SUNCRM_GetAgentExpenses(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentCheckinActivitiesDtl":
                        case "SUNCRM_GetAgentCheckinActivities":
                            using (Place_PitPadDataContext _dc_sunerp = new Place_PitPadDataContext(SUNERPconnectionString)) {
                                _rtnList.CheckinActivities = _dc_sunerp.SUNCRM_GetAgentCheckinActivities(param[0]).ToList();
                                _rtnList.CheckinActivitiesDtl = _dc_sunerp.SUNCRM_GetAgentCheckinActivitiesDtl(param[0]).ToList();
                            }
                            foreach (var item in _rtnList.CheckinActivities) {
                                item.DtlLst = _rtnList.CheckinActivitiesDtl.Where(x => x.wCustWinLossTranRID == item.wCustWinLossTranRID).ToList();
                            }
                            break;
                        case "SUNCRM_GetAgentSchedule":

                            using (Place_PitPadDataContext _dc_sunapi = new Place_PitPadDataContext(SUNERPconnectionString)) {
                                _rtnList.Schedule = _dc_sunapi.SUNCRM_GetAgentScheduleByDate(param[0], DateTime.Parse(param[1]).AddDays(-3), DateTime.Parse(param[1]).AddDays(3), ref errCode, ref errMsg).ToList();

                                _rtnList.AgentActivity = _dc_sunapi.SUNCRM_GetAgentActivityDate(param[0], DateTime.Parse(param[1]), ref errCode, ref errMsg).ToList();
                            }
                            break;
                        case "SUNCRM_GetAgentMeetUp":
                            _rtnList.Meet = _dc.SUNCRM_GetAgentMeetUpV2(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentRequest":
                            _rtnList.Request = _dc.SUNCRM_GetAgentComment(param[0], "R").ToList();
                            break;
                        case "SUNCRM_GetAgentComplaint":
                            _rtnList.Complaint = _dc.SUNCRM_GetAgentComment(param[0], "C").ToList();
                            break;
                        case "SUNCRM_GetAgentShoppingRecord":
                            _rtnList.ShoppingRecord = _dc.SUNCRM_GetAgentShoppingRecord(param[0], param[1]).ToList();
                            break;
                        case "SUNCRM_GetAgentPreferenceAndInterest":
                            //_rtnList.PreferenceAndInterest = _dc.SUNCRM_GetAgentPreferenceAndInterest(param[0]).ToList();
                            _rtnList.PreferenceMaster = _dc.SUNCRM_GetAgentPreferenceAndInterestV2_Master().ToList();
                            _rtnList.PreferenceDetail = _dc.SUNCRM_GetAgentPreferenceAndInterestV2_Details(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentFavoriteVIPHotel":
                            _rtnList.FavoriteVIPHotel = _dc.SUNCRM_GetAgentFavoriteVIPHotel(param[0]).ToList();
                            break;

                        //沒用到的sp
                        case "SUNCRM_GetAgentCodeInResult":
                            //_rtnList.CodeIn = _dc.SUNCRM_GetAgentCodeIn(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentTreeView":
                            //_rtnList.TreeView = _dc.SUNCRM_GetAgentTreeView(param[0]).ToList();
                            break;
                    }
                }
                pMsg = "OK:" + spName;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = "sp name：" + spName + ",error message:" + _ex.Message;
                AcsUtils.WriteEvtLog(spName, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetQuickTranRequestWithLoginUsr(SetQuickTranRequestWithLoginUsrRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                SetQuickTranRequestResult _rtn = new SetQuickTranRequestResult();
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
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
                                wToDeviceUID = r.wDeviceUID,
                                wUpdBy = pRt.pUsrRIDLst != null && pRt.pUsrRIDLst.Count > 0 ? pRt.pUsrRIDLst[0] : -1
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

        public List<GetCustWinLossDtl_DraftResult> GetCustWinLossDtl_Draft(GetCustWinLossDtl_DraftRt pRt, ref string pMsg) {
            List<GetCustWinLossDtl_DraftResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustWinLossDtl_Draft(pRt.pCustWinLossTranRID).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustWinLossDtl_Draft", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustWinLossDtl_Draft(SetCustWinLossDtl_DraftRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCustWinLossDtl_DraftResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCustWinLossDtl_Draft(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref _rtnRowID, ref pErrCode, ref pMsg);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowID ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetIpadCrashLog(SetIpadCrashLogRt pRt) {
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.SetIpadCrashLog(pRt.pException, pRt.pCrashTime, pRt.pUserName, pRt.pVersion);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVersionResult> GetVersion(GetVersionRt pRt, ref string pMsg) {
            List<GetVersionResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetVersion(pRt.pType, pRt.pVersion).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoleFunctionList_ByTypeResult> GetRoleFunctionList(GetRoleFunctionList_ByTypeRt pRt, ref string pMsg) {
            List<GetRoleFunctionList_ByTypeResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetRoleFunctionList_ByType(pRt.pUsrId, pRt.pType, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetProcessMDContactNotes(SetProcessMDContactNotesRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    XElement pDtlXML = null;
                    string _pXMLStr = Transform.ToXML<GetMDContactNotesLstResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    string _pDtlXMLStr = Transform.ToXML<GetMDContactNotesDtlLstResult>(pRt.pDltLst).InnerXml;
                    pDtlXML = XElement.Parse(_pDtlXMLStr);

                    _rtnRowID = _dc.SetProcessMDContactNotes(pXML, pDtlXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).Select(s => s.RowID).FirstOrDefault();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowID ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranInForPlaceByCageV2Result> GetRollTranInForPlaceByCageV2(GetRollTranInForPlaceByCageV2Rt pRt, ref string pMsg) {
            List<GetRollTranInForPlaceByCageV2Result> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _elgStr = "";
                    using (Place_PitPadDataContext _dc2 = new Place_PitPadDataContext(connectionString_rpt)) {
                        GetPlaceExcludeLineGrpResult _elg = _dc2.GetPlaceExcludeLineGrp(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, "").FirstOrDefault();
                        _elgStr = _elg == null ? "" : _elg.wPlaceExcludeLineGrp ?? "";

                    }
                    _rtnList = _dc.GetRollTranInForPlaceByCageV2(pRt.pCompNo, pRt.pCageCodeIn, pRt.pLineGrp, _elgStr, pRt.pShowOffline, pRt.pDate, pRt.pRowID, pRt.pCustomerName, pRt.pStatus, pRt.pSMSStatus).OrderBy(q => q.wPlaceCount).ThenByDescending(q => q.wUpdDt).ThenBy(q => q.RowID).ThenBy(q => q.wSort1).ThenBy(q => q.wSort2).ThenBy(q => q.wSort3).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SC_GetCustInfoResult> SC_GETCustInfo(GetCustInfo_PlaceRt pRt, ref string pMsg) {
            List<SC_GetCustInfoResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(SUNERPconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.SC_GetCustInfo(pRt.pAgentCodeIn, pRt.pRollTranNo, pRt.pDate, pRt.pRecType, pRt.pTableCodeIn, pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool CheckCustWinLossSeat(CheckCustWinLossSeatRt pRt, ref string pMsg) {
            List<CheckCustWinLossSeatResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _rtnList = _dc.CheckCustWinLossSeat(pRt.pTableCodeIn, pRt.pSeatID, pRt.pSeatType, pRt.pCustWinLossRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList.Count > 0 ? false : true;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentTypeRatioResult> GetAgentTypeRatio(GetAgentTypeRatioRt pRt, ref string pMsg) {
            List<GetAgentTypeRatioResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentTypeRatio(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDContactNotesByRollTranNoResult> GetMDContactNotesByRollTranNo(GetMDContactNotesByRollTranNoRt pRt, ref string pMsg) {
            List<GetMDContactNotesByRollTranNoResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMDContactNotesByRollTranNo(pRt.pRollTranNo).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgent_ByKeyResult GetAgent_ByKey(GetAgentByKeyRt pRt, ref string pMsg) {
            GetAgent_ByKeyResult _rtn = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgent_ByKey(String.IsNullOrWhiteSpace(pRt.AgentCodeIn) ? (pRt.RowID ?? -1).ToString() : pRt.AgentCodeIn).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDContactNotesDtlLstResult> GetMDContactNotesDtlLst(GetMDContactNotesDtlLstRt pRt, ref string pMsg) {
            List<GetMDContactNotesDtlLstResult> _rtnList = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetMDContactNotesDtlLst(pRt.pRefRowID).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_AgentAuth_PitPadResult> GetAgentSummary_AgentAuth_PitPad(GetAgentSummary_AgentAuth_PitPadRt pRt, ref string pMsg) {
            List<GetAgentSummary_AgentAuth_PitPadResult> _rtnList = new List<GetAgentSummary_AgentAuth_PitPadResult>();

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummary_AgentAuth_PitPad(pRt.pAgentCodeIn, pRt.pType).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthByCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentFollowResult> GetAgentFollow(GetAgentFollowRt pRt, ref string pMsg) {
            List<GetAgentFollowResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollow(pRt.pAgentCodeIn, pRt.pDeptRid, pRt.pLineGrp, pRt.pStatus, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentFollowDtl_ByAgentCodeInResult> GetAgentFollowDtl_ByAgentCodeIn(GetAgentFollowDtl_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetAgentFollowDtl_ByAgentCodeInResult> _rtnList = null;
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollowDtl_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pStatus).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentFollowDtl_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentIdentityLstResult> GetAgentIdentityLst(GetAgentIdentityLstRt pRt, ref string pMsg) {
            try {
                List<GetAgentIdentityLstResult> _rtnList = new List<GetAgentIdentityLstResult>();

                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentIdentityLst(pRt.pAgentCodeIn, pRt.pDeptRid).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentSummary_PitPadResult GetAgentSummary_PitPad(GetAgentSummary_PitPadRt pRt, ref string pMsg) {
            GetAgentSummary_PitPadResult _rtn = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentSummary_PitPad(pRt.bCageCodeIn, pRt.pAgentCode, pRt.pAgentCodeIn).FirstOrDefault();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentRelation_DisplayResult> GetAgentRelation_Display(GetAgentRelation_DisplayRt pRt, ref string pMsg) {
            List<GetAgentRelation_DisplayResult> _rtn = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentRelation_Display(pRt.pAgentCodeIn, pRt.pOtherAgent).ToList();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentLevel_PitPadResult> GetAgentLevel_PitPad(GetAgentLevel_PitPadRt pRt, ref string pMsg) {
            List<GetAgentLevel_PitPadResult> _rtn = null;

            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentLevel_PitPad(pRt.pAgentCodeIn, pRt.pYearMth).ToList();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetOpenTranRequest_PitPad(SetOpenTranRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (Place_PitPadDataContext _dc = new Place_PitPadDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLhdr = null;
                    if (pRt.pHdrData != null) {
                        List<GetOpenTranRequestResult> lst = new List<GetOpenTranRequestResult>();
                        lst.Add(pRt.pHdrData);
                        string _pXMLStrHdr = Transform.ToXML(lst).InnerXml;
                        pXMLhdr = XElement.Parse(_pXMLStrHdr);
                    }

                    XElement pXMLdtl = null;
                    if (pRt.pDtlData != null) {
                        string _pXMLStrDtl = Transform.ToXML(pRt.pDtlData).InnerXml;
                        pXMLdtl = XElement.Parse(_pXMLStrDtl);
                    }

                    _dc.SetOpenTranRequest_PitPad(pXMLhdr, pXMLdtl, pRt.bMainCompNo, 0, pRt.bNonceToken, null, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRemark", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }
}
