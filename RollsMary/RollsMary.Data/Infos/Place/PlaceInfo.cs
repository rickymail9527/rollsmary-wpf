using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Web;
using System.Xml;
using System.Xml.Linq;
using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.Api.RequestModels;
using RollsMary.Data.Api.ResponseModels;
using RollsMary.Data.DataContext.Place_CRMContext;
using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Data.RequestModels.Place;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using SMSEngine;
using SMSEngine.Models;

namespace RollsMary.Data.Infos.Place {

    public class PlaceInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private string SUNERPconnectionString_rpt = RollsMary.Data.Properties.Settings.Default.SUNERPRptConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;

        //     private string connectionString_sunerp = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;

        public List<GetCustWinLossTranByCompResult> GetCustWinLossTranByComp(GetCustWinLossTranByCompRt pRt, ref string pMsg) {
            List<GetCustWinLossTranByCompResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    GetPlaceExcludeLineGrpResult _elg = _dc.GetPlaceExcludeLineGrp(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, "").FirstOrDefault();
                    string _elgStr = _elg == null ? "" : _elg.wPlaceExcludeLineGrp ?? "";

                    _rtnList = _dc.GetCustWinLossTranByComp(pRt.pLocation, pRt.pLocationGrp, pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, _elgStr, pRt.pDate, pRt.pCurrCode, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranInForPlaceByCageResult> GetRollTranInForPlaceByCage(GetRollTranInForPlaceByCageRt pRt, ref string pMsg) {
            List<GetRollTranInForPlaceByCageResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        public List<GetRollTranDtlByTranResult> GetRollTranDtlByTran(GetRollTranDtlByTranRt pRt, ref string pMsg) {
            List<GetRollTranDtlByTranResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetRollTranDtlByTran(pRt.pTranNo).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoleFunctionList_ByTypeResult> GetRoleFunctionList(GetRoleFunctionList_ByTypeRt pRt, ref string pMsg) {
            List<GetRoleFunctionList_ByTypeResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public List<GetIOU_PLACEResult> GetIOU(GetIOURt pRt, ref string pMsg) {
            List<GetIOU_PLACEResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetIOU_PLACE(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pRollTranNo, pRt.pStartDateTime, pRt.pCurrCode, pRt.pCurrCodeAvailable).ToList();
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
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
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

        public List<GetCompTableResult> GetCompTable(GetCompTableRt pRt, ref string pMsg) {
            List<GetCompTableResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        public List<GetTableSummaryResult> GetTableSummary(RollsMary.Data.RequestModels.OnlyBaseRt pRt, ref string pMsg) {
            List<GetTableSummaryResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetTableSummary().ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTableResult> GetTable(GetTableRt pRt, ref string pMsg) {
            List<GetTableResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetTable(pRt.pCompNo, pRt.bCageCodeIn, pRt.pTableCName, pRt.pRoomCName, pRt.pStatus, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTableDtl_ByTableCodeInResult> GetTableDtl_ByTableCodeIn(GetTableDtl_ByTableCodeInRt pRt, ref string pMsg) {
            List<GetTableDtl_ByTableCodeInResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                    _rtnList = _dc.GetTableDtl_ByTableCodeIn(pRt.pTableCodeIn, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetTableDtl_ByRowIdResult GetTableDtl_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetTableDtl_ByRowIdResult _rtn = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                    _rtn = _dc.GetTableDtl_ByRowId(pRt.RowID).FirstOrDefault();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg; ;
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetRemark(SetRemarkRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public List<GetFloorPlanResult> GetFloorPlan(GetFloorPlanRt pRt, ref string pMsg) {
            List<GetFloorPlanResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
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

        public string SetFloorPlan(SetFloorPlanRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetFloorPlanResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetFloorPlan(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetFloorPlan", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetFloorPlanSeat(SetFloorPlanSeatRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public string SetTableTran(SetTableTranRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTableDtl_ByRowIdResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetTableTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "" : pMsg;
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCreditTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustWinLoss_PLACEResult> GetCustWinLoss(GetCustWinLossRt pRt, ref string pMsg) {
            List<GetCustWinLoss_PLACEResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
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

        public List<GetPlaceShiftResult> GetPlaceShift(GetPlaceShiftRt pRt, ref string pMsg) {
            List<GetPlaceShiftResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        public long SetCustWinLoss(SetCustWinLossRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            GetCustWinLossTranForLiveGameMemberResult _orgCustWinLossTranResult = null;
            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            pRt.pData.wCageCodeIn = pRt.bCageCodeIn;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public DateTime? SetPlaceShift(SetPlaceShiftRt pRt, ref int? pErrCode, ref string pMsg) {
            DateTime? _shiftDate = null;

            if (pRt == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _shiftDate = _dc.SetShiftCut_PLACE(pRt.pCompNo, pRt.pCageCodeIn, pRt.pUpdBy, pRt.bNonceToken, ref pErrCode, ref pMsg).Select(s => s.wShiftDate).FirstOrDefault();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _shiftDate;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRemark_PLACEResult> GetRemark(GetRemarkRt pRt, ref string pMsg) {
            List<GetRemark_PLACEResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        public void SetPlaceQuitRollTran(SetPlaceQuitRollTranRt pRt, ref int? pErrCode, ref string pMsg) {
            string _pXmlStr = string.Empty;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    int? pCntProblemOperateStatusFirst = null;
                    int? pCntProblemOperateStatusSecond = null;
                    string pMessage = string.Empty;
                    if (IsOperateNewDbFlow()) {
                        List<GetRollTranDtlOperateByTranNoResult> _valueResult = _dc.GetRollTranDtlOperateByTranNo(pRt.pRollTranTranNo).ToList();
                        _pXmlStr = Transform.ToXML<GetRollTranDtlOperateByTranNoResult>(_valueResult).InnerXml;
                        XmlElement _pXml = Transform.ToXmlElement(XElement.Parse(_pXmlStr));
                        WS_OPDB.OPDB_GetValue_SetPlaceQuitRollTranRt _valueRt = new WS_OPDB.OPDB_GetValue_SetPlaceQuitRollTranRt() {
                            pXML = _pXml,
                            bMainCompNo = pRt.bMainCompNo,
                            pCompNo = pRt.pCompNo,
                            pCustWinLoss = pRt.pCustWinLoss,
                            pUpdBy = pRt.pUpdBy,
                            bActionType = 'C'
                        };

                        if (_valueResult != null && _valueResult.Count > 0) {
                            //這裡加try..catch的原因是因為調用RollMary_Operate的時候出問題需要handle，然後繼續處理
                            try {
                                WS_OPDB.OperateDbSoapClient _opDbS = new WS_OPDB.OperateDbSoapClient();
                                _opDbS.OPDB_GetValue_SetPlaceQuitRollTran(_valueRt, ref pCntProblemOperateStatusFirst, ref pCntProblemOperateStatusSecond, ref pMessage, ref pMsg);
                            } catch {

                            }
                        }

                        _dc.SetPlaceQuitRollTran(pRt.bMainCompNo, pRt.pCompNo, pRt.pRollTranTranNo, pRt.pCustWinLoss, pRt.pUpdBy, pCntProblemOperateStatusFirst, pCntProblemOperateStatusSecond, pMessage, ref pErrCode, ref pMsg);
                        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && _valueResult != null && _valueResult.Count > 0) {
                            _valueRt.bActionType = 'U';
                            string _pRefNo = null;
                            if (_valueResult != null && _valueResult.Count > 0) {
                                _pRefNo = string.Join(",", _valueResult.Where(s => !string.IsNullOrEmpty(s.wOperateTranRefNo)).Select(k => k.wOperateTranRefNo));//如果有多個暫時用“,”分隔開
                            }
                            OPDB_GetValue_SetPlaceQuitRollTran(_valueRt, pRt, _pXmlStr, _pRefNo, ref pCntProblemOperateStatusFirst, ref pCntProblemOperateStatusSecond, ref pMessage, ref pMsg);
                        }
                    } else {
                        _dc.SetPlaceQuitRollTran(pRt.bMainCompNo, pRt.pCompNo, pRt.pRollTranTranNo, pRt.pCustWinLoss, pRt.pUpdBy, pCntProblemOperateStatusFirst, pCntProblemOperateStatusSecond, pMessage, ref pErrCode, ref pMsg);
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "" : pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetRollTranSMSStatus(SetRollTranSMSStatusRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _dc.SetRollTranSMSStatus(pRt.pRollTranRid, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "" : pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerByAgentCodeInResult> GetCustomerByAgentCodeIn(GetCustomerByAgentCodeInRt pRt, ref string pMsg) {
            List<GetCustomerByAgentCodeInResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerByAgentCodeIn(pRt.pAgentCodeIn, pRt.pRollTranNo, pRt.pGroup, pRt.bPageSize, pRt.bPageNum).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustWinLossRemarkResult> GetCustWinLossRemark(GetCustWinLossRemarkRt pRt, ref string pMsg) {
            List<GetCustWinLossRemarkResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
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

        public List<GetTableStatusResult> GetTableStatus(GetTableStatusRt pRt, ref string pMsg) {
            List<GetTableStatusResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTableStatus().ToList();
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
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        public List<string> SetSMSTableRoll(SetSMSTableRollRt pRt, ref string pMsg) {
            List<string> _rtnList = new List<string>();

            try {
                using (SMSEngineCore _se = new SMSEngineCore()) {
                    using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                        Share.Models.SMS.SMSRollingModel _SMSRolling = _dc.GetSMSRolling(pRt.pRollTranRID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSRollingModel>()).FirstOrDefault();

                        List<long> _rollRIDList = _dc.GetCustWinLossByRollTran(pRt.pRollTranNo).Select(s => s.wCustWinLossRID).ToList();
                        List<GetCustWinLossRemarkResult> _cwlRemarkList = new List<GetCustWinLossRemarkResult>();

                        foreach (long _rollRID in _rollRIDList) {
                            List<GetCustWinLossRemarkResult> _list = _dc.GetCustWinLossRemark(_rollRID, 99999, 1).ToList();
                            if (_list != null && _list.Count() > 0) {
                                _cwlRemarkList.AddRange(_list);
                            }
                        }

                        _SMSRolling.CustWinLossRemarkList = _cwlRemarkList.Where(w => w.wIsAddCapital == 'Y').Select(s => s.CastWithPropertyNames<CustWinLossRemarkModel>()).ToList();

                        List<GetSMSLineIOUOutstandingResult> _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(pRt.pIOUCompNo, "", "", pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pRefNoBPlay, "").ToList();
                        _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();

                        string _upBody = "";

                        bool _isDirectlyInvolved = true;
                        int _smsLevel = 1;

                        foreach (GetSMSLineIOUOutstandingResult _IOU in _SMSLineIOUOutstanding) {
                            try {
                                string _lang = LanguageUtils.CountryCodeToLangCode(_IOU.wWrittenLang);

                                List<SMSStage1Model> _l1List = _dc.GetSMSLvl1Template(SMSTemplateType.SMS_TABLEROLL.ToString(), (int)RecipientType.AGENT, _lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage1Model>()).ToList();
                                List<SMSStage2Model> _l2List = _dc.GetSMSLvl2Template(SMSTemplateType.SMS_TABLEROLL.ToString(), (int)RecipientType.AGENT, _lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage2Model>()).ToList();
                                List<SMSStage3Model> _l3List = _dc.GetSMSLvl3Template(SMSTemplateType.SMS_TABLEROLL.ToString(), (int)RecipientType.AGENT, _lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage3Model>()).ToList();

                                _se.SetRules(_l1List, _l2List, _l3List);

                                SMSEbola _SMSEbola = new SMSEbola() {
                                    Lang = _lang,//pRt.bLang,
                                    TemplateType = TemplateType.SMS_TABLEROLL,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                    RecipientType = RecipientType.AGENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                };

                                SMSTableRollModel _trm = _IOU.CastWithPropertyNames<SMSTableRollModel>();

                                _trm.wCageName = pRt.bLineGrpCompCName;

                                _trm.wAgentList = _SMSLineIOUOutstanding.Select(s => new Share.Models.SMS.AgentModel() {
                                    wAgentCode = s.wAgentCode,
                                    wCName = s.wAgentCName,
                                    wGroupNo = s.wGroupNo,
                                    wAgentNo = s.wAgentNo,
                                    wUseCode = s.wAgentCode + " " + s.wAgentCName
                                }).ToList();

                                _trm.wIOUList = pRt.pIOUList.Select(s => s.CastWithPropertyNames<Share.Models.SMS.IOUModel>()).ToList();
                                _trm.wUpBody = _upBody;
                                _trm.wCageName = pRt.pCageName;
                                _trm.wIsDirectlyInvolved = _isDirectlyInvolved;
                                _trm.wSMSLevel = _smsLevel;
                                _trm.wExculeAgent = pRt.pExcludeAgent;

                                _upBody = _trm.wUpBody;

                                _SMSEbola.Data.Add("Rolling", _SMSRolling);
                                _SMSEbola.Data.Add("TableRoll", _trm);

                                //wCageName
                                _SMSEbola = _se.SMSEngineProcess(
                                    _SMSEbola
                                    , null);

                                if (_IOU.wIsShareGrp != 'Y') {
                                    _rtnList.Add(_SMSEbola.DebugStageList.Last().Content);
                                }

                                _isDirectlyInvolved = false;

                                pMsg = "";
                            } catch (Exception _ex) {
                                AcsUtils.WriteEvtLog("", _ex);
                            } finally {
                                _smsLevel++;
                            }
                        }
                    }
                }

                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetTable_ByRowIdResult> GetTable_ByRowId(RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetTable_ByRowIdResult> _rtn = new List<GetTable_ByRowIdResult>();
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetTable_ByRowId(pRt.RowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTable_ByRowId", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public SetTableResult SetTable(SetTableRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                SetTableResult _rtnList = new SetTableResult();
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTable_ByRowIdResult>(pRt.pData).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.SetTable(_pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTable", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetSysTable_ByItemCode_PlaceResult> GetSysTable_ByItemCode_Place(string pItemCode, ref string pMsg) {
            List<GetSysTable_ByItemCode_PlaceResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetSysTable_ByItemCode_Place(pItemCode).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTableSummary_ByCompNoResult> GetTableSummary_ByCompNo(RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetTableSummary_ByCompNoResult> _rtn = new List<GetTableSummary_ByCompNoResult>();
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetTableSummary_ByCompNo(pRt.bMainCompNo, pRt.bMainCageCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTableSummary_ByCompNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetMCustomerTelbLogBySessionIDResult> GetMCustomerTelbLogBySessionID(GetMCustomerTelbLogBySessionIDRt pRt, ref string pMsg) {
            List<GetMCustomerTelbLogBySessionIDResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        public List<GetIOUByRollTranNo_PLACEResult> GetIOUByRollTranNo_PLACE(GetIOUByRollTranNo_PLACERt pRt, ref string pMsg) {
            List<GetIOUByRollTranNo_PLACEResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        public List<GetCustTotalWinLossByRollTranNo_PLACEResult> GetCustTotalWinLossByRollTranNo_PLACE(GetCustTotalWinLossByRollTranNo_PLACERt pRt, ref string pMsg) {
            List<GetCustTotalWinLossByRollTranNo_PLACEResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustTotalWinLossByRollTranNo_PLACE(pRt.pRollTranNo).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool CheckPlaceShift(CheckPlaceShiftRt pRt, ref string pMsg) {
            bool? _rtn = false;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CheckPlaceShift(pRt.pCompNo, pRt.pCageCodeIn, ref _rtn);
                }
                pMsg = "OK";
                return _rtn ?? false;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranDtl_PLACEResult> GetOperateTranDtl_PLACE(GetOperateTranDtl_PLACERt pRt, ref string pMsg) {
            List<GetOperateTranDtl_PLACEResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranDtl_PLACE(pRt.pCompNo).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetOperateTranDtl_PLACE", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetProcessOperatingApprovalResult> SetProcessOperatingApproval(SetProcessOperatingApprovalRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetProcessOperatingApprovalResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    Dictionary<string, object> _dicLang = new Dictionary<string, object>();
                    _dicLang.Add("wRefNo", Share.Resources.Lang.global_txtRefNo);
                    _dicLang.Add("txtAddCapital", Share.Resources.Lang.txtAddCapital);
                    _dicLang.Add("txtCancel", Share.Resources.Lang.txtCancel);
                    XElement _langXML = null;
                    string _langXMLStr = Transform.ToXML(_dicLang).InnerXml;
                    _langXML = XElement.Parse(_langXMLStr);
                    _rtnList = _dc.SetProcessOperatingApproval(pRt.bMainCompNo, pRt.pOperateTranDtlRID, pRt.pStatusOperate, pRt.pSetStatusPlace, pRt.pRolling, pRt.pWinLoss, _langXML, pRt.pUpdBy, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessOperatingApproval", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustWinLossTranByCustomerResult> GetCustWinLossTranByCustomer(GetCustWinLossTranByCustomerRt pRt, ref string pMsg) {
            List<GetCustWinLossTranByCustomerResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        public List<GetCustomerCountTelebetTranResult> GetCustomerCountTelebetTran(GetCustomerCountTelebetTranRt pRt, ref string pMsg) {
            List<GetCustomerCountTelebetTranResult> _rtn = new List<GetCustomerCountTelebetTranResult>();
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCustomerCountTelebetTran(pRt.pCompNo, pRt.pOperateType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOURefNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetPlaceNotifyTranLstResult> GetPlaceNotifyTranLst(GetPlaceNotifyTranLstRt pRt, ref string pMsg) {
            List<GetPlaceNotifyTranLstResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPlaceNotifyTranLst(pRt.pCompNo).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPlaceNotifyTranMDLstResult> GetPlaceNotifyTranMDLst(GetPlaceNotifyTranLstRt pRt, ref string pMsg) {
            List<GetPlaceNotifyTranMDLstResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPlaceNotifyTranMDLst(pRt.pCompNo).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetRemark_InReading_PLACEResult> GetRemark_InReading_PLACE(GetRemark_InReading_PLACERt pRt, ref string pMsg) {
            List<GetRemark_InReading_PLACEResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        public long SetPlaceNotifyTran(SetPlaceNotifyTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetPlaceNotifyTranLstResult> _lst = new List<GetPlaceNotifyTranLstResult>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetPlaceNotifyTranLstResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    SetPlaceNotifyTranResult _rslt = _dc.SetPlaceNotifyTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref _rtnRowId, ref pErrCode, ref pMsg).FirstOrDefault();

                    if (_rslt != null)
                        _rtnRowId = _rslt.RowID;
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
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public List<GetShiftUser_PlaceFollowResult> GetShiftUser_PlaceFollow(GetShiftUser_PlaceFollowRt pRt, ref string pMsg) {
            List<GetShiftUser_PlaceFollowResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShiftUser_PlaceFollow(pRt.pDate, pRt.pCompNo, pRt.pDeptCode, pRt.pShift, pRt.pRejectUseID, pRt.pSetDateTime).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAllShiftUser_PlaceResult> GetAllShiftUser_Place(GetAllShiftUser_PlaceRt pRt, ref string pMsg) {
            List<GetAllShiftUser_PlaceResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAllShiftUser_Place(pRt.pDate, pRt.pCompNo, pRt.pDeptCode, pRt.pShift, pRt.pSetDateTime).ToList();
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
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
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

        public List<GetCompWinLossTranResult> GetCompWinLossTran(GetCompWinLossTranRt pRt, ref string pMsg) {
            List<GetCompWinLossTranResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                    _rtnList = _dc.GetCompWinLossTran(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLocation, pRt.pFromDate, pRt.pToDate, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompWinLossTranDtl_ByCompWLTranRIDResult> GetCompWinLossTranDtl_ByCompWLTranRID(GetCompWinLossTranDtl_ByCompWLTranRIDRt pRt, ref string pMsg) {
            List<GetCompWinLossTranDtl_ByCompWLTranRIDResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                    _rtnList = _dc.GetCompWinLossTranDtl_ByCompWLTranRID(pRt.pCompWLTranRowID, pRt.pCompNo, pRt.bCageCodeIn, pRt.pDate, pRt.pSpecialRole, pRt.pIsTemplate).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetCompWinLossTranDtl(SetCompWinLossTranDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCompWinLossTranDtl_ByCompWLTranRIDResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCompWinLossTranDtl(pXML, pRt.bMainCompNo, pRt.bNonceToken, pRt.pDate, pRt.pCageCodeIn, pRt.pCurrCode, pRt.pCompWLTranRowID, pRt.pUpdBy, ref pErrCode, ref pMsg, 'N', pRt.pSpecialRole);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetFloorPlan", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTable_MaroonResult> GetTable_Maroon(GetTable_MaroonRt pRt, ref string pMsg) {
            List<GetTable_MaroonResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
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

        public List<GetLastPlaceShiftResult> GetLastPlaceShift(GetLastPlaceShiftRt pRt, ref string pMsg) {
            List<GetLastPlaceShiftResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                    _rtnList = _dc.GetLastPlaceShift(pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool CheckCustWinLossSeat(CheckCustWinLossSeatRt pRt, ref string pMsg) {
            List<CheckCustWinLossSeatResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public int GetOperateTranDtl_PLACE_Cnt(GetOperateTranDtl_PLACE_CntRt pRt, ref string pMsg) {
            int _rtn = 0;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    WS_OPDB.OPDB_GetValue_GetOperateTranDtl_PLACERt _valueRt = new WS_OPDB.OPDB_GetValue_GetOperateTranDtl_PLACERt();
                    _valueRt.pCompNo = pRt.pCompNo;
                    WS_OPDB.OperateDbSoapClient _ops = new WS_OPDB.OperateDbSoapClient();
                    List<WS_OPDB.OPDB_GetValue_GetOperateTranDtl_PLACEResult> _valueResult = _ops.OPDB_GetValue_GetOperateTranDtl_PLACE(_valueRt, ref pMsg).ToList();
                    if (_valueResult != null && _valueResult.Count > 0) {
                        List<OpTableCodeKeyModel> _keyValueList = new List<OpTableCodeKeyModel>();
                        //_keyValueList.AddRange(
                        //        from o in _valueResult
                        //        group o by o.wUpdBy into g
                        //        select new OpTableCodeKeyModel { wKey = g.Key.ToString(), wTableName = "mUsr" });

                        _keyValueList.AddRange(
                                from o in _valueResult
                                group o by o.wGameSite
                                into g
                                select new OpTableCodeKeyModel { wKey = g.Key.ToString(), wTableName = "mCompany" });

                        XElement _pXML = null;
                        string _pXMLStr = Transform.ToXML<OpTableCodeKeyModel>(_keyValueList).InnerXml;
                        _pXML = XElement.Parse(_pXMLStr);

                        List<GetOperateTranDtl_PLACE_ForPlaceResult> _getValueList = _dc.GetOperateTranDtl_PLACE_ForPlace(_pXML).ToList();

                        if (_getValueList != null && _getValueList.Count > 0) {
                            //_valueResult.ForEach(r => r.wAgentCode = _getValueList.Where(s => s.wTableName == "mAgent" && s.wKey == r.wAgentCodeIn).Select(s => s.wValue).FirstOrDefault());
                            //_valueResult.ForEach(r => r.wAgentCode_Display = r.wAgentCode_Display == "" ? _getValueList.Where(s => s.wTableName == "mAgent" && s.wKey == r.wAgentCodeIn).Select(s => s.wValue1).FirstOrDefault() : r.wAgentCode_Display);
                            //_valueResult.ForEach(r => r.wUpdCName = _getValueList.Where(s => s.wTableName == "mUsr" && s.wKey == r.wUpdBy.ToString()).Select(s => s.wValue).FirstOrDefault());
                            _valueResult.ForEach(r => r.wHaveStaff = _getValueList.Where(s => s.wTableName == "mCompany" && s.wKey == r.wGameSite.ToString()).Select(s => s.wValue).FirstOrDefault());
                        }

                        //left join 的where 條件
                        _valueResult = _valueResult.Where(r => !string.IsNullOrEmpty(r.wHaveStaff)).ToList();
                        _rtn = _valueResult.Count;
                    }
                }

                pMsg = "";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetOperateTranDtl_PLACE_Cnt", _ex);
                throw new Exception(_ex.Message);
            }
        }


        /// <summary>
        /// 版面：Ipad抄表List
        /// </summary>
        public List<GetCustWinLossReadingResult> GetCustWinLossReading(GetCustWinLossReadingRt pRt, ref string pMsg) {
            List<GetCustWinLossReadingResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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
        /// 版面：ipad客人詳細左面借貸單List下半部分界一半顯示相關户口 (跟信貸監控相關戶口同埋其他戶口)
        /// </summary>
        //public List<GetAgentRelation_ByAgentCodeInResult> GetAgentRelation_ByAgentCodeIn(GetAgentRelation_ByAgentCodeInRt pRt, ref string pMsg) {
        //    List<GetAgentRelation_ByAgentCodeInResult> _rtnList = null;
        //    try {
        //        using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
        //            _rtnList = _dc.GetAgentRelation_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public long SetCustWinLossReading(SetCustWinLossReadingRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            if (pRt == null || pRt.pLst == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public List<GetCustWinLossRemarkByRollTranNoResult> GetCustWinLossRemarkByRollTranNo(GetCustWinLossRemarkByRollTranNoRt pRt, ref string pMsg) {
            List<GetCustWinLossRemarkByRollTranNoResult> _rtnList = new List<GetCustWinLossRemarkByRollTranNoResult>();
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustWinLossRemarkByRollTranNo(pRt.pRollTranNo).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void CallBookCoinsFundOut(SetProcessCustExternalRollModel pData, decimal pCashWithdrawal, ref int? pRtnCode, ref string pErrMsg) {
            Dictionary<string, string> _tempSignDict = new Dictionary<string, string>();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _privateKey = string.Empty;
            string _sign = string.Empty;
            int? _sRtnCode = 0;

            using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable_ByItemCode_Place("BookCoins_API_URL").Select(s => s.wValue).FirstOrDefault() ?? "";
                _privateKey = _dc.GetSysTable_ByItemCode_Place("BookCoins_Sign_KEY").Select(s => s.wValue).FirstOrDefault() ?? "";
                _syncURL += "/createOrder/toRefund";

                //Original Data
                _tempSignDict.Add("goUserId", pData.wCustomerID.ToString());
                _tempSignDict.Add("currCode", "CNY");
                _tempSignDict.Add("fundOutAmount", ((int)(pData.wCapitalAmt + pData.wWinLossAmt - pCashWithdrawal)).ToString());
                _tempSignDict.Add("remark", "");

                RASCryptography _rsa = new RASCryptography();
                _sign = _rsa.Sign(Utils.CreateFormattedPostRequest(_tempSignDict), _privateKey);

                try {
                    _dict.Add("goUserId", pData.wCustomerID.ToString());
                    _dict.Add("currCode", "CNY");
                    _dict.Add("fundOutAmount", ((int)(pData.wCapitalAmt + pData.wWinLossAmt - pCashWithdrawal)).ToString());
                    _dict.Add("remark", "");
                    _dict.Add("outTradeNo", (pData.wCustExternalRollRid.ToString() + "-H")); // For specify session exit
                    _dict.Add("sign", _sign);

                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("CallBookCoinsFundOut", ex);
                }

                if (!_res.StartsWith("[Err]")) {
                    _res = _res.TrimStart('\"');
                    _res = _res.TrimEnd('\"');
                    _res = _res.Replace("\\", "");
                    BookCoinsAPIRpModel _resObj = JsonConvert.DeserializeObject<BookCoinsAPIRpModel>(_res,
                                                    new JsonSerializerSettings {
                                                        NullValueHandling = NullValueHandling.Ignore
                                                    });
                    if (_resObj != null) {
                        pRtnCode = (_resObj.status) ? 0 : 999;
                        pErrMsg = _resObj.message;
                    }
                } else {
                    pRtnCode = 999;
                    pErrMsg = _res;
                }
                _dc.WriteApiLog(99, "CallBookCoinsFundOut", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pData.wCustExternalRollRid, "C", DateTime.UtcNow.AddHours(8), "", ref _sRtnCode, ref pErrMsg);
                if (_sRtnCode != 0) {
                    //If WriteApiLog has error.
                    pRtnCode = _sRtnCode;
                }
            }
        }

        public List<SetProcessCustExternalRollResult> SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt, ref int? pErrCode, ref string pMsg, ref long? pCustomerRid, ref long? pCustExternalRollRid) {
            List<SetProcessCustExternalRollResult> _rtnList = new List<SetProcessCustExternalRollResult>();
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public List<SetCustExternalRollSettleResult> SetCustExternalRollSettle(SetCustExternalRollSettleRt pRt, ref int? pRtnCode, ref string pErrMessage) {
            List<SetCustExternalRollSettleResult> _rtnList = new List<SetCustExternalRollSettleResult>();
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.SetCustExternalRollSettle(pRt.bMainCompNo, pRt.pCustExternalRollRid, pRt.pCustWinLossAmt, pRt.pUpdby, ref pRtnCode, ref pErrMessage).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMessage, pRtnCode)) {
                    pErrMessage = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pErrMessage = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessCustExternalRoll", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string UpdateAgentTypeRatio(UpdateAgentTypeRatioRt pRt, ref int? pRtnCode, ref string pErrMessage) {
            List<int> _rtnList = new List<int>();
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.UpdateAgentTypeRatio(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pDate, pRt.pCompNo, pRt.bCageCodeIn, pRt.bMainCompNo, pRt.bMainCageCodeIn, ref pRtnCode, ref pErrMessage);
                }

                if (AcsUtils.IsOutputMessageOK(pErrMessage, pRtnCode)) {
                    pErrMessage = "OK";
                }
                return pErrMessage;
            } catch (Exception _ex) {
                pErrMessage = _ex.Message;
                AcsUtils.WriteEvtLog("UpdateAgentTypeRatio", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private bool IsOperateNewDbFlow() {
            using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                if (_dc.GetSysTable_ByItemCode_Place(ConstantString.KEY_IS_OPERATE_NEW_DB_FLOW).Select(s => s.wValue).FirstOrDefault() == "Y") {
                    return true;
                }
            }
            return false;
        }

        public long SetSysTable(SetSysTableRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtn = -1;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSysTable_ByItemCode_PlaceResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetSysTable(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                    _rtn = 1;
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }


        public int OPDB_GetValue_SetPlaceQuitRollTran(WS_OPDB.OPDB_GetValue_SetPlaceQuitRollTranRt pValueRt, SetPlaceQuitRollTranRt pRt, string pXmlStr, string pRefNo, ref int? pCntProblemOperateStatusFirst, ref int? pCntProblemOperateStatusSecond, ref string pMessage, ref string pMsg) {
            WS_OPDB.OperateDbSoapClient _opDbS = new WS_OPDB.OperateDbSoapClient();
            int _count = 0;
            try {
                _count = _opDbS.OPDB_GetValue_SetPlaceQuitRollTran(pValueRt, ref pCntProblemOperateStatusFirst, ref pCntProblemOperateStatusSecond, ref pMessage, ref pMsg);
                pMsg = "OK";
                return _count;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("OperateRollsMaryNetwork", _ex);
                CallApi_SetPlaceQuitRollTran(pRt, pXmlStr, _opDbS.Endpoint.ListenUri.ToString(), pRefNo, ref pMsg);
                //throw new Exception(_ex.Message);
                return _count;
            }
        }

        public List<GetCustWinLoss_RelatedResult> GetCustWinLossRelated(long pRowID, ref string pMsg) {
            List<GetCustWinLoss_RelatedResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCustWinLoss_Related(pRowID).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustWinLoss_Related", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSCustWinLossRemarkResult> GetSMSCustWinLossRemark(long pCustWinLossTranRID, ref string pMsg) {
            List<GetSMSCustWinLossRemarkResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetSMSCustWinLossRemark(pCustWinLossTranRID).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSCustWinLossRemark", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustWinLossTranForTable(SetCustWinLossTranForTableRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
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
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public long SetQuickTranRequest(SetQuickTranRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                SetQuickTranRequestResult _rtn;
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public List<GetQuickTranRequestByStaffResult> GetQuickTranRequestByStaff(long pFollowStaffId, int pCompNo, string pDeviceUID, ref string pMsg) {
            List<GetQuickTranRequestByStaffResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public List<GetQuickTranRequestByRowIDResult> GetQuickTranRequestByRowID(long pRowID, ref string pMsg) {
            List<GetQuickTranRequestByRowIDResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        //棄用，以後可以刪了
        public SUNCRM_GetAgentResult SUNCRM_GetAgent(string pAgentCodeIn, string pAgentCode, string pAgentTypeAP, ref string pMsg) {
            SUNCRM_GetAgentResult agent = new SUNCRM_GetAgentResult();
            try {
                using (Place_CRMDataContext _dc = new Place_CRMDataContext(connectionString)) {
                    _dc.CommandTimeout = 180;
                    agent.Profile = _dc.SUNCRM_GetAgentProfile(pAgentCodeIn).ToList();
                    agent.Follow = _dc.SUNCRM_GetAgentFollow(pAgentCodeIn).ToList();
                    agent.Type_tags = _dc.SUNCRM_GetAgentType_tags(pAgentCodeIn).ToList();
                    agent.Image = _dc.SUNCRM_GetAgentImage(pAgentCodeIn).ToList();
                    agent.Performance = _dc.SUNCRM_GetAgentPerformance(pAgentCodeIn).ToList();

                    agent.Performance_Rolling = _dc.SUNCRM_GetAgentPerformance_Rolling(pAgentCodeIn, pAgentTypeAP).ToList();
                    agent.Credit = _dc.SUNCRM_GetAgentCredit(pAgentCodeIn).ToList();
                    agent.Credit_tags = _dc.SUNCRM_GetAgentCredit_tags(pAgentCodeIn).ToList();
                    agent.CheckIn = _dc.SUNCRM_GetAgentCheckIn(pAgentCodeIn).ToList();

                    agent.GamingProducts = _dc.SUNCRM_GetAgentGamingProducts(pAgentCodeIn).ToList();
                    agent.WinLossDtl = _dc.SUNCRM_GetAgentWinLossDtl(pAgentCodeIn).ToList();

                    using (Place_CRMDataContext _dc_sunerp = new Place_CRMDataContext(SUNERPconnectionString_rpt)) {

                        agent.CheckIn_tags = _dc.SUNCRM_GetAgentCheckIn_tags(pAgentCodeIn).ToList();
                        agent.LastActivity = _dc.SUNCRM_GetAgentLastActivity(pAgentCodeIn).ToList();
                    }

                }

                pMsg = "";
                return agent;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgent All", _ex);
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
                using (Place_CRMDataContext _dc = new Place_CRMDataContext(connectionString)) {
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
                            using (Place_CRMDataContext _dc_sunerp = new Place_CRMDataContext(SUNERPconnectionString_rpt)) {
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

                            using (Place_CRMDataContext _dc_sunerp = new Place_CRMDataContext(SUNERPconnectionString_rpt)) {
                                _rtnList.LastActivity = _dc_sunerp.SUNCRM_GetAgentLastActivity(param[0]).ToList();

                            }
                            break;

                        //right bar所需sp
                        case "SUNCRM_GetAgentExpenses":
                            _rtnList.Expenses = _dc.SUNCRM_GetAgentExpenses(param[0]).ToList();
                            break;
                        case "SUNCRM_GetAgentCheckinActivitiesDtl":
                        case "SUNCRM_GetAgentCheckinActivities":
                            using (Place_CRMDataContext _dc_sunerp = new Place_CRMDataContext(SUNERPconnectionString_rpt)) {
                                _rtnList.CheckinActivities = _dc_sunerp.SUNCRM_GetAgentCheckinActivities(param[0]).ToList();
                                _rtnList.CheckinActivitiesDtl = _dc_sunerp.SUNCRM_GetAgentCheckinActivitiesDtl(param[0]).ToList();
                            }
                            foreach (var item in _rtnList.CheckinActivities) {
                                item.DtlLst = _rtnList.CheckinActivitiesDtl.Where(x => x.wCustWinLossTranRID == item.wCustWinLossTranRID).ToList();
                            }
                            break;
                        case "SUNCRM_GetAgentSchedule":
                            using (Place_CRMDataContext _dc_sunerp = new Place_CRMDataContext(SUNERPconnectionString_rpt)) {
                                _rtnList.Schedule = _dc.SUNCRM_GetAgentScheduleByDate(param[0], DateTime.Parse(param[1]).AddDays(-3), DateTime.Parse(param[1]).AddDays(3), ref errCode, ref errMsg).ToList();
                                _rtnList.AgentActivity = _dc_sunerp.SUNCRM_GetAgentActivityDate(param[0], DateTime.Parse(param[1]), ref errCode, ref errMsg).ToList();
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

        //棄用，以後可以刪了
        public SUNCRM_GetAgentResult SUNCRM_GetAgentInRightBar(string pAgentCodeIn, ref string pMsg) {
            SUNCRM_GetAgentResult agent = new SUNCRM_GetAgentResult();
            try {
                using (Place_CRMDataContext _dc = new Place_CRMDataContext(connectionString)) {
                    _dc.CommandTimeout = 120;
                    //消費項目
                    agent.Expenses = _dc.SUNCRM_GetAgentExpenses(pAgentCodeIn).ToList();
                    //需求
                    agent.Request = _dc.SUNCRM_GetAgentComment(pAgentCodeIn, "R").ToList();

                    //投訴
                    agent.Complaint = _dc.SUNCRM_GetAgentComment(pAgentCodeIn, "C").ToList();
                    //消費記錄
                    //agent.ShoppingRecord = _dc.SUNCRM_GetAgentShoppingRecord(pAgentCodeIn).ToList();
                    //喜好
                    agent.PreferenceAndInterest = _dc.SUNCRM_GetAgentPreferenceAndInterest(pAgentCodeIn).ToList();
                    //戶口資訊
                    agent.FavoriteVIPHotel = _dc.SUNCRM_GetAgentFavoriteVIPHotel(pAgentCodeIn).ToList();

                }
                using (Place_CRMDataContext _dc = new Place_CRMDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = 120;
                    //消費項目
                    // agent.Expenses = _dc.SUNCRM_GetAgentExpenses(pAgentCodeIn).ToList();
                    //最近入場
                    agent.LastActivity = _dc.SUNCRM_GetAgentLastActivity(pAgentCodeIn).ToList();
                    //入場動態
                    agent.CheckinActivities = _dc.SUNCRM_GetAgentCheckinActivities(pAgentCodeIn).ToList();
                    agent.CheckinActivitiesDtl = _dc.SUNCRM_GetAgentCheckinActivitiesDtl(pAgentCodeIn).ToList();
                    foreach (var item in agent.CheckinActivities) {
                        item.DtlLst = agent.CheckinActivitiesDtl.Where(x => x.wCustWinLossTranRID == item.wCustWinLossTranRID).ToList();
                    }

                    //行程
                    //agent.Schedule = _dc.SUNCRM_GetAgentSchedule(pAgentCodeIn).ToList();
                    //客戶接觸
                    //agent.Meet = _dc.SUNCRM_GetAgentMeetUp(pAgentCodeIn).ToList();
                    //需求
                    // agent.Request = _dc.SUNCRM_GetAgentComment(pAgentCodeIn, "R").ToList();

                    //投訴
                    // agent.Complaint = _dc.SUNCRM_GetAgentComment(pAgentCodeIn, "C").ToList();
                    //消費記錄
                    //agent.ShoppingRecord = _dc.SUNCRM_GetAgentShoppingRecord(pAgentCodeIn).ToList();
                    //喜好
                    // agent.PreferenceAndInterest = _dc.SUNCRM_GetAgentPreferenceAndInterest(pAgentCodeIn).ToList();
                    //戶口資訊
                    // agent.FavoriteVIPHotel = _dc.SUNCRM_GetAgentFavoriteVIPHotel(pAgentCodeIn).ToList();

                }

                pMsg = "OK";
                return agent;
            } catch (Exception _ex) {
                pMsg = _ex.ToString();
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentInRightBar All", _ex);
                throw new Exception(_ex.ToString());
            }
        }

        public List<GetCompWinLossTranRatioResult> GetCompWinLossTranRatio(GetCompWinLossTranRatioRt pRt, ref string pMsg) {
            List<GetCompWinLossTranRatioResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetCompWinLossTranRatio(pRt.pType, pRt.pCode, pRt.pYearMth, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetCompWinLossTranRatio(SetCompWinLossTranRatioRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                SetCompWinLossTranRatioResult _rtn = new SetCompWinLossTranRatioResult();
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCompWinLossTranRatioResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetCompWinLossTranRatio(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCompWinLossTranRatio", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDContactNotesLstResult> GetMDContactNotesLst(GetMDContactNotesLstRt pRt, ref string pMsg) {
            List<GetMDContactNotesLstResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetMDContactNotesLst(pRt.pRowID, pRt.bMainCompNo, pRt.bCageCodeIn, pRt.pYearMth).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDContactNotesDtlLstResult> GetMDContactNotesDtlLst(GetMDContactNotesDtlLstRt pRt, ref string pMsg) {
            List<GetMDContactNotesDtlLstResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        public long SetMDContactNotes(SetMDContactNotesRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    XElement pDtlXML = null;
                    string _pXMLStr = Transform.ToXML<GetMDContactNotesLstResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _pXMLStr = Transform.ToXML<GetMDContactNotesDtlLstResult>(pRt.pDltLst).InnerXml;
                    pDtlXML = XElement.Parse(_pXMLStr);

                    _rtnRowID = _dc.SetMDContactNotes(pXML, pDtlXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);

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

        public long SetQuickTranRequestWithLoginUsr(SetQuickTranRequestWithLoginUsrRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                SetQuickTranRequestResult _rtn = new SetQuickTranRequestResult();
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public SCMv2APIRespModel CallSCMZoneDayCutOff(int? pCompNo, string pCageCodeIn) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            List<GetTelebetCompSet_PlaceResult> _telebetCompSetList = new List<GetTelebetCompSet_PlaceResult>();

            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;
            DateTime _lastPlaceShiftDate;
            DateTime _lastPlaceShiftDateTime;
            string _yearMth = string.Empty;

            using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                List<GetPlaceShiftResult> _placeShiftLst = new List<GetPlaceShiftResult>();
                GetPlaceShiftResult _lastPlaceShift = new GetPlaceShiftResult();
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _telebetCompSetList = _dc.GetTelebetCompSet_Place(pCompNo, pCageCodeIn, "").ToList();


                using (PlaceDataContext _dc2 = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _lastPlaceShiftDate = _dc2.GetLastPlaceShift(pCompNo, pCageCodeIn).Select(s => s.wDate).FirstOrDefault();
                }
                _placeShiftLst = _dc.GetPlaceShift(pCompNo, pCageCodeIn, 1, 1).ToList();
                if (_placeShiftLst.Count > 0) {
                    _lastPlaceShiftDateTime = _placeShiftLst.FirstOrDefault().wEndDateTime ?? DateTime.UtcNow.AddHours(8);
                    _yearMth = _placeShiftLst.FirstOrDefault().wYear + _placeShiftLst.FirstOrDefault().wMonth;
                }
                _lastPlaceShiftDateTime = _dc.GetPlaceShift(pCompNo, pCageCodeIn, 1, 1).Select(s => s.wEndDateTime).FirstOrDefault() ?? DateTime.UtcNow.AddHours(8);
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                } else {
                    return _rtn;
                }

                _syncURL += "/api/V2/Rollex/RollexUpdateZoneDayCutOff";

                try {
                    _dict.Add("ZoneCd", _zoneCd);
                    _dict.Add("Day", _lastPlaceShiftDate.ToString(ConstantString.STR_DATETIME));
                    _dict.Add("CageStartDate", _lastPlaceShiftDateTime.ToString(ConstantString.STR_DATETIME));
                    _dict.Add("Month", _yearMth);

                    _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    if (!_res.StartsWith("[Err]")) {
                        SCMv2APIRespModel _resObj = JsonConvert.DeserializeObject<SCMv2APIRespModel>(_res);
                        if (_resObj != null) {
                            _rtn = _resObj;
                        }
                    } else {
                        if (!_res.Contains("Bad Request.")) {
                            //AddRetrySCMRequestToApiLog("FUNDIN_V2", _syncURL, Utils.CreateFormattedPostRequest(_dict), pTelebetTranDtlRid);
                        }
                    }
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("RollexUpdateZoneDayCutOff", ex);
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "RollexUpdateZoneDayCutOff", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
                //WriteApiLog(99, "PreFundIn", _syncURL, CreateFormattedPostRequest(_dict), "O", "Rollex", _res, pRowID, "C");

                return _rtn;
            }
        }

        public List<GetCustomerMemberClub_CompanyResult> GetCustomerMemberClub_Company(GetCustomerMemberClub_CompanyRt pRt, ref string pMsg) {
            List<GetCustomerMemberClub_CompanyResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetCustomerMemberClub_Company(pRt.pCustomerRID, pRt.pCompNo, pRt.pAgentCodeIn).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustWinLossTableStaffLstResult> GetCustWinLossTableStaffLst(GetCustWinLossTableStaffLstRt pRt, ref string pMsg) {
            List<GetCustWinLossTableStaffLstResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);




                    _rtnList = _dc.GetCustWinLossTableStaffLst(pRt.pCompNo, pRt.pCageCodeIn, pRt.pStatus, pRt.pSort, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long UpdateCustWinLossRemark_CopyAll(UpdateCustWinLossRemark_CopyAllRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _dc.UpdateCustWinLossRemark_CopyAll(pRt.pCustWinLossTranRID, pRt.pRemarkType, pRt.bMainCompNo, pRt.bNonceToken, ref _rtnRowID, ref pErrCode, ref pMsg);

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

        public long SetProcessMDContactNotes(SetProcessMDContactNotesRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    XElement pDtlXML = null;
                    string _pXMLStr = Transform.ToXML<GetMDContactNotesLstResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    string _pDtlXMLStr = Transform.ToXML<GetMDContactNotesDtlLstResult>(pRt.pDltLst).InnerXml;
                    pDtlXML = XElement.Parse(_pDtlXMLStr);

                    _rtnRowID = _dc.SetProcessMDContactNotes(pXML, pDtlXML, pRt.pIsEditbyMDFollow, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).Select(s => s.RowID).FirstOrDefault();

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
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _elgStr = "";
                    using (PlaceDataContext _dc2 = new PlaceDataContext(connectionString_rpt)) {
                        GetPlaceExcludeLineGrpResult _elg = _dc2.GetPlaceExcludeLineGrp(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, "").FirstOrDefault();
                        _elgStr = _elg == null ? "" : _elg.wPlaceExcludeLineGrp ?? "";

                    }
                    //  GetPlaceExcludeLineGrpResult _elg = _dc.GetPlaceExcludeLineGrp(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, "").FirstOrDefault();
                    //   string _elgStr = _elg == null ? "" : _elg.wPlaceExcludeLineGrp ?? "";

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

        public List<GetCustWinLossTranByCompV2Result> GetCustWinLossTranByCompV2(GetCustWinLossTranByCompV2Rt pRt, ref string pMsg) {
            List<GetCustWinLossTranByCompV2Result> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _elgStr = "";
                    using (PlaceDataContext _dc2 = new PlaceDataContext(connectionString_rpt)) {
                        GetPlaceExcludeLineGrpResult _elg = _dc2.GetPlaceExcludeLineGrp(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, "").FirstOrDefault();
                        _elgStr = _elg == null ? "" : _elg.wPlaceExcludeLineGrp ?? "";

                    }
                    //   GetPlaceExcludeLineGrpResult _elg = _dc.GetPlaceExcludeLineGrp(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, "").FirstOrDefault();
                    //    string _elgStr = _elg == null ? "" : _elg.wPlaceExcludeLineGrp ?? "";

                    _rtnList = _dc.GetCustWinLossTranByCompV2(pRt.pLocation, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pLineGrp, _elgStr, pRt.pDate, pRt.pCurrCode, pRt.pStatus, pRt.pCustomerName).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentTripDtlByTranResult> GetAgentTripDtlByTran(GetAgentTripDtlByTranRt pRt, ref string pMsg) {
            List<GetAgentTripDtlByTranResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _rtnList = _dc.GetAgentTripDtlByTran(pRt.pTranNo, pRt.pCustWinLossTranRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRollTranPlaceAgentPhotoResult> GetRollTranPlaceAgentPhoto(GetRollTranInForPlaceByCageV2Rt pRt, ref string pMsg) {
            List<GetRollTranPlaceAgentPhotoResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    GetPlaceExcludeLineGrpResult _elg = _dc.GetPlaceExcludeLineGrp(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, "").FirstOrDefault();
                    string _elgStr = _elg == null ? "" : _elg.wPlaceExcludeLineGrp ?? "";

                    _rtnList = _dc.GetRollTranPlaceAgentPhoto(pRt.pCompNo, pRt.pCageCodeIn, pRt.pLineGrp, _elgStr, pRt.pShowOffline, pRt.pDate, pRt.pRowID, pRt.pSizeType).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranDtlByTranV2Result> GetRollTranDtlByTranV2(GetRollTranDtlByTranV2Rt pRt, ref string pMsg) {
            List<GetRollTranDtlByTranV2Result> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetRollTranDtlByTranV2(pRt.pTranNo).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentTripListByRollInTimeResult> GetAgentTripListByRollInTime(GetAgentTripListByRollInTimeRt pRt, ref string pMsg) {
            List<GetAgentTripListByRollInTimeResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetAgentTripListByRollInTime(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pRollInTime, pRt.pRollTranRowID).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetProcessTrip(SetProcessTripRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;

                    string _pXMLStr = Transform.ToXML<GetTripListResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnRowID = _dc.SetProcessTrip(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg);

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

        public long SetProcessWinLoss_MDTravelMeetUp(SetProcessWinLoss_MDTravelMeetUpRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnRowID = 0;
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<MDTravelMeetUpModel>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetProcessWinLoss_MDTravelMeetUp(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);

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

        public List<GetMDContactNotesByRollTranNoResult> GetMDContactNotesByRollTranNo(GetMDContactNotesByRollTranNoRt pRt, ref string pMsg) {
            List<GetMDContactNotesByRollTranNoResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public List<GetMDContactNotesByRefRIDResult> GetMDContactNotesByRefRID(GetMDContactNotesByRefRIDRt pRt, ref string pMsg) {
            List<GetMDContactNotesByRefRIDResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMDContactNotesByRefRID(pRt.pRefRID, pRt.pRefTable).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDBossPhoto_ByAgentCodeInResult> GetMDBossPhoto_ByAgentCodeIn(GetMDBossPhoto_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetMDBossPhoto_ByAgentCodeInResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMDBossPhoto_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pSizeType).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDBossPhoto_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetCustWinLossTranLogResult> GetCustWinLossTranLog(GetCustWinLossTranLogRt pRt, ref string pMsg) {
            List<GetCustWinLossTranLogResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustWinLossTranLog(pRt.pCustWinLossTranRID).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustWinLossTranLog", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgentTypeRatioResult> GetAgentTypeRatio(GetAgentTypeRatioRt pRt, ref string pMsg) {
            List<GetAgentTypeRatioResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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

        public GetAgent_ByKeyResult GetAgent_ByKey(GetAgentByKeyRt pRt, ref string pMsg) {
            GetAgent_ByKeyResult _rtn = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        public GetAgent_ByKeyResult SetAgent(SetAgentRt pRt, ref int? pErrCode, ref string pMsg, bool isSyncFromQLine = false) {
            try {
                if (pRt.bActionType == 'I') {
                    return InsertMAgent(pRt, ref pErrCode, ref pMsg);
                } else {
                    return UpdateMAgent(pRt, ref pErrCode, ref pMsg);
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgent_ByKeyResult InsertMAgent(SetAgentRt pRt, ref int? pErrCode, ref string pMsg) {
            return ForInsertMAgent(pRt, ref pErrCode, ref pMsg, false);
        }

        public GetAgent_ByKeyResult ForInsertMAgent(SetAgentRt pRt, ref int? __errorCode, ref string __errMsg, bool isSyncFromQLine = false) {
            using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<GetAgent_ByKeyResult>(pRt.pAgentLstData).InnerXml;
                pXML = XElement.Parse(_pXMLStr);

                XElement pXML_UsrSMSTel = null;
                string _pXMLStr_UsrSMSTel = Transform.ToXML<GetUsrSMSTel_ByUserResult>(pRt.pUsrSMSTelData).InnerXml;
                pXML_UsrSMSTel = XElement.Parse(_pXMLStr_UsrSMSTel);

                XElement pXML_UsrSMSGroupSet = null;
                string _pXMLStr_UsrSMSGroupSet = Transform.ToXML<GetUsrSMSGroupSetResult>(pRt.pUsrSMSGroupSetData).InnerXml;
                pXML_UsrSMSGroupSet = XElement.Parse(_pXMLStr_UsrSMSGroupSet);

                XElement pXML_TranLogDetail = null;

                var agentCodeIn = pRt.pAgentLstData[0].wAgentCodeIn;

                var obj = _dc.SetAgentInsert("", ref __errorCode, ref __errMsg, pRt.bMainCompNo, pXML, true, pXML_UsrSMSTel, pXML_UsrSMSGroupSet, pXML_TranLogDetail).FirstOrDefault();
                agentCodeIn = (obj == null) ? string.Empty : obj.wAgentCodeIn;

                var row = _dc.GetAgent_ByKey(agentCodeIn).FirstOrDefault();


                if (AcsUtils.IsOutputMessageOK(__errMsg, __errorCode)) {
                    __errMsg = "OK";
                }

                return row;
            }
        }

        public GetAgent_ByKeyResult UpdateMAgent(SetAgentRt pRt, ref int? pErrCode, ref string pMsg) {
            return ForUpdateMAgent(pRt, ref pErrCode, ref pMsg, false);
        }

        public GetAgent_ByKeyResult ForUpdateMAgent(SetAgentRt pRt, ref int? __errorCode, ref string __errMsg, bool isSyncFromQLine = false) {
            using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                var currentmAgent = pRt.pAgentLstData[0];
                bool _isQLine = (currentmAgent.wLineGrp == "Q") ? true : false;
                bool _terminable = false;
                if (_isQLine) {
                    Dictionary<string, string> _parameters = new Dictionary<string, string>()
                            {
                               {"apiName","CheckAgentTerminable"},
                               {"suncityAgentCodeIn", currentmAgent.wAgentCodeIn}
                           };
                    string _response = PostDataImmediately("CaliApiURL", _parameters);
                    _terminable = (_response.Contains("true")) ? true : false;
                }

                // Check the record exist if exist can't terminate
                if (currentmAgent.wType != "AUTH" && currentmAgent.wStatus == 'T') {
                    var _anyTran = _dc.GetAgentAnyTran(currentmAgent.wAgentCodeIn, "N").FirstOrDefault();
                    //判斷Operate部分是否使用RollsMary_Operate
                    if (IsOperateNewDbFlow()) {
                        WS_OPDB.OPDB_GetValue_GetAgentAnyTranRt _valueRt = new WS_OPDB.OPDB_GetValue_GetAgentAnyTranRt() { pAgentCodeIn = currentmAgent.wAgentCodeIn };
                        WS_OPDB.OperateDbSoapClient _ops = new WS_OPDB.OperateDbSoapClient();
                        int _valueResult = _ops.OPDB_GetValue_GetAgentAnyTran(_valueRt, ref __errMsg);
                        if (__errMsg == "OK") {
                            _anyTran.wOtherCnt = _valueResult;
                        }
                    }
                    if (_anyTran.wChipTranCnt != 0 || _anyTran.wExpTranCnt != 0 || _anyTran.wIOUTranCnt != 0 || _anyTran.wRollTranCnt != 0 ||
                        _anyTran.wDownAgentCnt != 0 || _anyTran.wOtherCnt != 0 || (_terminable == false && _isQLine)) {
                        throw new Exception(Lang.global_msgAgentHasTran);
                    }
                }

                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<GetAgent_ByKeyResult>(pRt.pAgentLstData).InnerXml;
                pXML = XElement.Parse(_pXMLStr);

                XElement pXML_UsrSMSTel = null;
                string _pXMLStr_UsrSMSTel = Transform.ToXML<GetUsrSMSTel_ByUserResult>(pRt.pUsrSMSTelData).InnerXml;
                pXML_UsrSMSTel = XElement.Parse(_pXMLStr_UsrSMSTel);

                XElement pXML_UsrSMSGroupSet = null;
                string _pXMLStr_UsrSMSGroupSet = Transform.ToXML<GetUsrSMSGroupSetResult>(pRt.pUsrSMSGroupSetData).InnerXml;
                pXML_UsrSMSGroupSet = XElement.Parse(_pXMLStr_UsrSMSGroupSet);

                XElement pXML_TranLogDetail = null;

                var agentCodeIn = pRt.pAgentLstData[0].wAgentCodeIn;
                bool _success = _dc.SetAgentUpdate("", ref __errorCode, ref __errMsg, pRt.bMainCompNo, pRt.bActionType.ToString(), pXML, true, pXML_UsrSMSTel, pXML_UsrSMSGroupSet, pXML_TranLogDetail) >= 0;
                if (!_success) {
                    int? _ErrorLogCode = 0;
                    string _ErrorMsg = "";
                    _dc.WriteErrorLog(pRt.bMainCompNo, pRt.bMainCompNo, "MAgentUpdate", __errMsg, ref _ErrorLogCode, ref _ErrorMsg);
                }


                if (__errorCode == 0) {
                    __errMsg = "OK";
                }

                var row = _dc.GetAgent_ByKey(agentCodeIn).FirstOrDefault();

                return row;
            }
        }

        public string PostDataImmediately(string pEndPointKey, Dictionary<string, string> pParameters) {
            string _endPoint = AcsUtils.GetWebConfigValue(pEndPointKey);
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



        public List<GetCustWinLossDtl_DraftResult> GetCustWinLossDtl_Draft(GetCustWinLossDtl_DraftRt pRt, ref string pMsg) {
            List<GetCustWinLossDtl_DraftResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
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
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCustWinLossDtl_DraftResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnRowID = _dc.SetCustWinLossDtl_Draft(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref _rtnRowID, ref pErrCode, ref pMsg);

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

        public List<GetFollowTeamMember_ByAgentCodeInResult> GetFollowTeamMember_ByAgentCodeIn(GetFollowTeamMember_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetFollowTeamMember_ByAgentCodeInResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetFollowTeamMember_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pDeptCode).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFollowTeamMember_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetIpadCrashLog(SetIpadCrashLogRt pRt) {
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.SetIpadCrashLog(pRt.pException, pRt.pCrashTime, pRt.pUserName, pRt.pVersion);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCustWinLossTran_MDAgentTypeResult GetCustWinLossTran_MDAgentType(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCustWinLossTran_MDAgentTypeResult _rtn = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                    _rtn = _dc.GetCustWinLossTran_MDAgentType(pRt.RowID).FirstOrDefault();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg; ;
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentAuthByCodeInResult> GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt, ref string pMsg) {
            List<GetAgentAuthByCodeInResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetAgentAuthByCodeIn(pRt.pAgentCodeIn, pRt.pType).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByGuidResult> GetDocumentByGuid(GetDocumentByGuidRt pRt, ref string pMsg) {
            List<GetDocumentByGuidResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetDocumentByGuid(pRt.pGuid, pRt.pSizeType).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetAgentFollowMD_ByAgentCodeInResult> GetAgentFollowMD_ByAgentCodeIn(GetAgentFollowMD_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetAgentFollowMD_ByAgentCodeInResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollowMD_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentFollowMD_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public void Add_ErrorLog(Add_ErrorLogRt pRt, ref string pMsg) {

            int? _errCode = 0;
            string _errMessage = "";
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.WriteErrorLog(pRt.pMainCompNo, pRt.pCompNo, pRt.pFormID, pRt.pError, ref _errCode, ref _errMessage);

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVersionResult> GetVersion(GetVersionRt pRt, ref string pMsg) {
            List<GetVersionResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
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

        #region CallApi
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

        private void CallApi_SetPlaceQuitRollTran(SetPlaceQuitRollTranRt pRt, string _pXmlStr, string pQueryStr, string pRefNo, ref string pMsg) {
            try {
                int? _errorCode = 0;
                Dictionary<string, string> _parameters = new Dictionary<string, string>();
                _parameters = pRt.CastDicionaryWithPropertyNames<SetPlaceQuitRollTranRt>();
                _parameters.Add("_pXmlStr", _pXmlStr);
                var populatedEndPoint = CreateFormattedPostRequest(_parameters);
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    //_dc.WriteApiLog(pRt.bMainCompNo, "RollsMary_to_OP_SetPlaceQuitRollTran", pQueryStr, populatedEndPoint, "O", "OperateDb", String.Empty, 0, null, "O", null, string.Empty, ref __errorCode, ref __errMsg);
                    _dc.WriteSysRetryProcess(pRt.bMainCompNo, "RollsMary_to_OP_SetPlaceQuitRollTran", null, pRt.pRollTranTranNo, pRefNo, pQueryStr, populatedEndPoint, String.Empty, 0, 'O', ref _errorCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, _errorCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }
        #endregion

        public List<GetSMSCustWinLossTripResult> GetSMSCustWinLossTrip(GetSMSCustWinLossTripRt pRt, ref long? pTripRid, ref string pMsg) {
            List<GetSMSCustWinLossTripResult> _rtnList = null;

            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSCustWinLossTrip(pRt.pTableRid, pRt.pTableName, pRt.pSMSType, ref pTripRid).ToList();
                }

                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOpenTranRequestLstResult> GetOpenTranRequestLst(GetOpenTranRequestLstRt pRt, ref string pMsg) {
            List<GetOpenTranRequestLstResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetOpenTranRequestLst(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pCurDateTimeFrom, pRt.pCurDateTimeTo, pRt.pAction, pRt.pStatus, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOpenTranRequestDtlLstResult> GetOpenTranRequestDtlLst(GetOpenTranRequestDtlLstRt pRt, ref string pMsg) {
            List<GetOpenTranRequestDtlLstResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetOpenTranRequestDtlLst(pRt.pRequestRid, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOpenTranRequestResult> GetOpenTranRequest(GetOpenTranRequestRt pRt, ref string pMsg) {
            List<GetOpenTranRequestResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetOpenTranRequest(pRt.pRowID).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetOpenTranRequestResult> SetOpenTranRequest(SetOpenTranRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetOpenTranRequestResult> _rtnLst = new List<SetOpenTranRequestResult>();
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetOpenTranRequestResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetOpenTranRequest(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetOpenTranRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDContactNotesAgentTypeRatioResult> GetMDContactNotesAgentTypeRatio(GetMDContactNotesAgentTypeRatioRt pRt) {
            List<GetMDContactNotesAgentTypeRatioResult> _rtnList = null;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetMDContactNotesAgentTypeRatio(pRt.pAgentCodeIn).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                //pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long CallCreateLiveGameAdmission(CallCreateLiveGameAdmissionRt pRt, ref int? pErrCode, ref string pMsg) {
            long _admissionID = 0;
            try {
                using (PlaceDataContext _dc = new PlaceDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    string _gameAdmissionEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "CREATE_LIVE_GAME_ADMISSION_URL").Select(s => s.wValue).FirstOrDefault();
                    GetCustWinLossTranForCreateLiveGameAdmissionResult _custWinLossTranResult = _dc.GetCustWinLossTranForCreateLiveGameAdmission(pRt.pCustWinLossTranRID).FirstOrDefault();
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

                        CreateLiveGameAdmissionRp _rtn = null;
                        try {
                            _rtn = Utils.CallApi<CreateLiveGameAdmissionRp>(_gameAdmissionEndPoint, "/api/Rollex/CreateLiveGameAdmission", _rt);
                            if (_rtn != null && !AcsUtils.IsOutputMessageOK(_rtn.message, _rtn.code)) {
                                pErrCode = _rtn.code;
                                pMsg = "Call Api CreateLiveGameAdmission Failed:" + "code:" + _rtn.code.ToString() + ((_rtn != null && !string.IsNullOrEmpty(_rtn.message)) ? ("Message:" + _rtn.message) : string.Empty);
                            }
                        } catch (Exception _apiEx) {
                            pMsg = "Call Api CreateLiveGameAdmission Failed:" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                        }

                        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && _rtn != null && _rtn.admissionId > 0) {
                            _admissionID = _rtn.admissionId;
                            _dc.SetCustWinLossTranAdmissionID(_custWinLossTranResult.RowID, _rtn.admissionId, 0, ref pErrCode, ref pMsg);
                        }
                    }

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _admissionID;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CallCreateLiveGameAdmission", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region "SUNERP"

        public List<DataContext.SUNERP.PlaceContext.SetFinanceAppsCageInfoResult> SetFinanceAppsCageInfo(SetFinanceAppsCageInfoRt pRt, ref int? pErrCode, ref string pMsg) {
            List<DataContext.SUNERP.PlaceContext.SetFinanceAppsCageInfoResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.PlaceContext.PlaceDataContext _dc = new DataContext.SUNERP.PlaceContext.PlaceDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                        TestMode = "0",
                        NonceToken = ""
                    };
                    string _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                    string _pJson = JsonConvert.SerializeObject(pRt.pLst);
                    _rtnList = _dc.SetFinanceAppsCageInfo(_pBaseJson, _pJson, 10, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<DataContext.SUNERP.PlaceContext.GetFinanceAppsCageInfoResult> GetFinanceAppsCageInfo(GetFinanceAppsCageInfoRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.PlaceContext.GetFinanceAppsCageInfoResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.PlaceContext.PlaceDataContext _dc = new DataContext.SUNERP.PlaceContext.PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetFinanceAppsCageInfo(0, pRt.pCompNo, pRt.bCageCodeIn, pRt.pCageName, "A", pRt.pLang).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.PlaceContext.GetFinanceAppsCage_ByRowIdResult> GetFinanceAppsCage_ByRowId(RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.PlaceContext.GetFinanceAppsCage_ByRowIdResult> _rtn = new List<DataContext.SUNERP.PlaceContext.GetFinanceAppsCage_ByRowIdResult>();
            try {
                using (DataContext.SUNERP.PlaceContext.PlaceDataContext _dc = new DataContext.SUNERP.PlaceContext.PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetFinanceAppsCage_ByRowId(pRt.RowID).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFinanceAppsCage_ByRowId", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public DataContext.SUNERP.PlaceContext.GetPitGamingInfoTotalAmtResult GetPitGamingInfoTotalAmt(GetPitGamingInfoTotalAmtRt pRt, ref string pMsg) {
            DataContext.SUNERP.PlaceContext.GetPitGamingInfoTotalAmtResult _rtn = null;
            try {
                using (DataContext.SUNERP.PlaceContext.PlaceDataContext _dc = new DataContext.SUNERP.PlaceContext.PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _rtn = _dc.GetPitGamingInfoTotalAmt(pRt.pCustWinLossTranRID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPitGamingInfoTotalAmt", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public DataContext.SUNERP.PlaceContext.GetTelebetCompSet_RollingResult GetTelebetCompSet(GetTelebetCompSetRt pRt, ref string pMsg) {
            DataContext.SUNERP.PlaceContext.GetTelebetCompSet_RollingResult _rtn = null;
            try {
                using (DataContext.SUNERP.PlaceContext.PlaceDataContext _dc = new DataContext.SUNERP.PlaceContext.PlaceDataContext(SUNERPconnectionString_rpt)) {
                    _rtn = _dc.GetTelebetCompSet_Rolling(pRt.pCompNo, pRt.pCageCodeIn, "").FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetCompSet", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion
    }
}
