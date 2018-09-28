using RollsMary.Place.PlaceService;
using RollsMary.Share;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Model;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Place.Service {
    public class PlaceRepository : IPlaceRepository {
        private PlaceServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            PlaceServiceClient _client = new PlaceServiceClient(_certBaseBinding, ConnectionSet.PlaceEndpointAddress);
            Utils.ConfigureCustomBinding<IPlaceService>(_client);
            return _client;
        }

        public async Task<GetCustWinLossTranByCompRp> GetCustWinLossTranByComp(string pLocation, string pLocationGrp, int? pCompNo, string pCageCodeIn, string pLineGrp, DateTime pDate, string pCurrCode, int pPageSize, int pPageNum) {
            GetCustWinLossTranByCompRp _rtn = new GetCustWinLossTranByCompRp();
            using (var _client = CreateClient()) {
                try {
                    GetCustWinLossTranByCompRt _rt = new GetCustWinLossTranByCompRt() {
                        pLocation = pLocation,
                        pLocationGrp = pLocationGrp,
                        pCompNo = pCompNo,
                        bCageCodeIn = pCageCodeIn,
                        pLineGrp = pLineGrp,
                        pDate = pDate,
                        pCurrCode = pCurrCode,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetCustWinLossTranByCompAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetRollTranInForPlaceByCageRp> GetRollTranInForPlaceByCage(int? pCompNo, string pCageCodeIn, string pLineGrp, string pShowOffline, DateTime? pDate, int pPageSize, int pPageNum) {
            GetRollTranInForPlaceByCageRp _rtn = new GetRollTranInForPlaceByCageRp();
            using (var _client = CreateClient()) {
                try {
                    GetRollTranInForPlaceByCageRt _rt = new GetRollTranInForPlaceByCageRt() {
                        pCompNo = pCompNo,
                        pCageCodeIn = pCageCodeIn,
                        pLineGrp = pLineGrp,
                        pShowOffline = pShowOffline,
                        pDate = pDate,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetRollTranInForPlaceByCageAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetRollTranDtlByTranRp> GetRollTranDtlByTran(string pTranNo, int pPageSize, int pPageNum) {
            GetRollTranDtlByTranRp _rtn = new GetRollTranDtlByTranRp();
            using (var _client = CreateClient()) {
                try {
                    GetRollTranDtlByTranRt _rt = new GetRollTranDtlByTranRt() {
                        pTranNo = pTranNo,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetRollTranDtlByTranAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetIOURp> GetIOU(int? pCompNo, string pAgentCodeIn, string pRollTranNo, DateTime? pStartDateTime, string pCurrCode, string pCurrCodeAvailable) {
            GetIOURp _rtn = new GetIOURp();
            using (var _client = CreateClient()) {
                try {
                    GetIOURt _rt = new GetIOURt() {
                        pCompNo = pCompNo,
                        pAgentCodeIn = pAgentCodeIn,
                        pRollTranNo = pRollTranNo,
                        pStartDateTime = pStartDateTime,
                        pCurrCode = pCurrCode,
                        pCurrCodeAvailable = pCurrCodeAvailable
                    };
                    _rtn = await _client.GetIOUAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetTableSummaryRp> GetTableSummary() {
            GetTableSummaryRp _rtn = new GetTableSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTableSummaryAsync(new OnlyBaseRt());
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetTableRp> GetTable(int pCompNo, string pCageCodeIn, string pTableCName, string pRoomCName, string pStatus, int pPageSize, int pPageNum) {
            GetTableRp _rtn = new GetTableRp();
            using (var _client = CreateClient()) {
                try {
                    GetTableRt _rt = new GetTableRt() {
                        pCompNo = pCompNo,
                        bCageCodeIn = pCageCodeIn,
                        pTableCName = pTableCName,
                        pStatus = pStatus,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetTableAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustomerRp> GetCustomer(string pAgentCodeIn, string pRollTranNo, string pCustName, string pGroup, char pStatus, int pPageSize, int pPageNum) {
            GetCustomerRp _rtn = new GetCustomerRp();
            using (var _client = CreateClient()) {
                try {
                    GetCustomerRt _rt = new GetCustomerRt() {
                        pAgentCodeIn = pAgentCodeIn,
                        pRollTranNo = pRollTranNo,
                        pCustName = pCustName,
                        pGroup = pGroup,
                        pStatus = pStatus,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetCustomerAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetTableDtl_ByRowIdRp> GetTableDtl_ByRowId(long rowid) {
            GetTableDtl_ByRowIdRp _rtn = new GetTableDtl_ByRowIdRp();
            using (var _client = CreateClient()) {
                try {
                    GetByRowIdRt _rt = new GetByRowIdRt() {
                        RowID = rowid
                    };
                    _rtn = await _client.GetTableDtl_ByRowIdAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustWinLossTran_MDAgentTypeRp> GetCustWinLossTran_MDAgentType(long rowid) {
            List<Task> _taskLst = new List<Task>();
            GetCustWinLossTran_MDAgentTypeRp _rtn = new GetCustWinLossTran_MDAgentTypeRp();
            GetCustWinLossTran_MDAgentTypeRp _rtnOffline = new GetCustWinLossTran_MDAgentTypeRp();
            using (var _client = CreateClient()) {
                try {
                    GetByRowIdRt _rt = new GetByRowIdRt() {
                        RowID = rowid
                    };

                    _taskLst.Add(Task.Run(async () => await _client.GetCustWinLossTran_MDAgentTypeAsync(_rt)));

                    //RollsMary 3.5 Offline
                    if (LoginInfo.wIsOffline) {
                        _rt.bIsOffline = LoginInfo.wIsOffline;
                        _taskLst.Add(Task.Run(async () => await _client.GetCustWinLossTran_MDAgentTypeAsync(_rt)));
                    }

                    Task.WaitAll(_taskLst.ToArray());

                    _rtn = ((Task<GetCustWinLossTran_MDAgentTypeRp>)_taskLst[0]).Result;

                    if (LoginInfo.wIsOffline) {
                        _rtnOffline = ((Task<GetCustWinLossTran_MDAgentTypeRp>)_taskLst[1]).Result;
                        if (_rtn.msg == "OK" && _rtnOffline.msg != "OK") {
                            _rtn.msg = _rtnOffline.msg;
                            _rtn.msgInfo = _rtnOffline.msgInfo;
                        }

                        if (_rtn.msg == "OK" && _rtnOffline.msg == "OK" && _rtnOffline.wData != null) {
                            _rtn.wData = _rtnOffline.wData;
                        }
                    }

                    //_rtn = await _client.GetCustWinLossTran_MDAgentTypeAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetTableDtl_ByTableCodeInRp> GetTableDtl_ByTableCodeIn(string pTableCodeIn, int pPageSize, int pPageNum) {
            GetTableDtl_ByTableCodeInRp _rtn = new GetTableDtl_ByTableCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    GetTableDtl_ByTableCodeInRt _rt = new GetTableDtl_ByTableCodeInRt() {
                        pTableCodeIn = pTableCodeIn,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum,
                        bIsOffline = LoginInfo.wIsOffline
                    };
                    _rtn = await _client.GetTableDtl_ByTableCodeInAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustWinLossRp> GetCustWinLoss(long pRowID, string pLineGrp, string pCurrCode, int pPageSize, int pPageNum) {
            GetCustWinLossRp _rtn = new GetCustWinLossRp();

            using (var _client = CreateClient()) {
                try {
                    GetCustWinLossRt _rt = new GetCustWinLossRt() {
                        pRowID = pRowID,
                        pLineGrp = pLineGrp,
                        pCurrCode = pCurrCode,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum,
                        bIsOffline = LoginInfo.wIsOffline
                    };

                    _rtn = await _client.GetCustWinLossAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetCustWinLossRp> SetCustWinLoss(SetCustWinLossRt pRt) {
            SetCustWinLossRp _rtn = new SetCustWinLossRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCustWinLossAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetPlaceShiftRp> SetPlaceShift(SetPlaceShiftRt pRt) {
            SetPlaceShiftRp _rtn = new SetPlaceShiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetPlaceShiftAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetPlaceShiftRp> GetPlaceShift(int pCompNo, string pCageCodeIn, int pPageSize, int pPageNum) {
            GetPlaceShiftRp _rtn = new GetPlaceShiftRp();
            using (var _client = CreateClient()) {
                try {
                    GetPlaceShiftRt _rt = new GetPlaceShiftRt() {
                        pCompNo = pCompNo,
                        bCageCodeIn = pCageCodeIn,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum,
                        bIsOffline = LoginInfo.wIsOffline
                    };
                    _rtn = await _client.GetPlaceShiftAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetPlaceQuitRollTranRp> SetPlaceQuitRollTran(SetPlaceQuitRollTranRt pRt) {
            SetPlaceQuitRollTranRp _rtn = new SetPlaceQuitRollTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetPlaceQuitRollTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranDtl_PLACE_CntRp> GetOperateTranDtl_PLACE_Cnt(GetOperateTranDtl_PLACE_CntRt pRt) {
            GetOperateTranDtl_PLACE_CntRp _rp = new GetOperateTranDtl_PLACE_CntRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTranDtl_PLACE_CntAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<SetRollTranSMSStatusRp> SetRollTranSMSStatus(long? pRollTranRid) {
            SetRollTranSMSStatusRp _rtn = new SetRollTranSMSStatusRp();
            using (var _client = CreateClient()) {
                try {
                    SetRollTranSMSStatusRt _rt = new SetRollTranSMSStatusRt() {
                        pRollTranRid = pRollTranRid,
                    };
                    _rtn = await _client.SetRollTranSMSStatusAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetSMSTableRollRp> SetSMSTableRoll(string pAgentCodeIn, string pCurrCode, string pRefNoBPlay, long pRollTranRID, List<GetIOU_PLACEResult> pIOUList, string pExcludeAgent, string pRollTranNo) {
            SetSMSTableRollRp _rtn = new SetSMSTableRollRp();
            using (var _client = CreateClient()) {
                try {
                    SetSMSTableRollRt _rt = new SetSMSTableRollRt() {
                        pIOUCompNo = LoginInfo.wCompNo,
                        pAgentCodeIn = pAgentCodeIn,
                        pCageName = LoginInfo.wLineGrpCompCName,
                        pCurrCode = pCurrCode,
                        pRefNoBPlay = pRefNoBPlay,
                        pRollTranRID = pRollTranRID,
                        pIOUList = pIOUList.ToArray(),
                        pExcludeAgent = pExcludeAgent,
                        pRollTranNo = pRollTranNo
                    };
                    _rtn = await _client.SetSMSTableRollAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustWinLossRemarkRp> GetCustWinLossRemark(long pTranRID, int pPageSize, int pPageNum) {
            List<Task> _taskLst = new List<Task>();
            GetCustWinLossRemarkRp _rtn = new GetCustWinLossRemarkRp();
            GetCustWinLossRemarkRp _rtnOffline = new GetCustWinLossRemarkRp();
            using (var _client = CreateClient()) {
                try {
                    GetCustWinLossRemarkRt _rt = new GetCustWinLossRemarkRt() {
                        pTranRID = pTranRID,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };

                    _taskLst.Add(Task.Run(async () => await _client.GetCustWinLossRemarkAsync(_rt)));

                    //RollsMary 3.5 offline
                    if (LoginInfo.wIsOffline) {
                        _rt.bIsOffline = LoginInfo.wIsOffline;
                        _taskLst.Add(Task.Run(async () => await _client.GetCustWinLossRemarkAsync(_rt)));
                    }

                    Task.WaitAll(_taskLst.ToArray());

                    _rtn = ((Task<GetCustWinLossRemarkRp>)_taskLst[0]).Result;

                    if (LoginInfo.wIsOffline) {
                        _rtnOffline = ((Task<GetCustWinLossRemarkRp>)_taskLst[1]).Result;

                        if (_rtn.wLst != null && _rtn.wLst.Count() > 0) {
                            _rtn.wLst = _rtn.wLst.Union(_rtnOffline.wLst).OrderBy(q => q.wSeqNo).ToArray();
                        } else {
                            _rtn.wLst = _rtnOffline.wLst;
                        }
                        _rtn.wRecordCount = _rtn.wLst.Count();
                        _rtn.wLst.Select(q => { q.wCnt = _rtn.wRecordCount; return q; }).ToList();
                        if (_rtn.msg == "OK" && _rtnOffline.msg != "OK") {
                            _rtn.msg = _rtnOffline.msg;
                            _rtn.msgInfo = _rtnOffline.msgInfo;
                        }
                    }

                    //_rtn = await _client.GetCustWinLossRemarkAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetTableStatusRp> GetTableStatus() {
            GetTableStatusRp _rtn = new GetTableStatusRp();
            using (var _client = CreateClient()) {
                try {
                    GetTableStatusRt _rt = new GetTableStatusRt() {
                    };
                    _rtn = await _client.GetTableStatusAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public SetRemarkRp SetCapitalRemark(SetRemarkRt pRt) {
            SetRemarkRp _rtn = new SetRemarkRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCapitalRemark(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public SetRemarkRp SetLeaveRemark(SetRemarkRt pRt) {
            SetRemarkRp _rtn = new SetRemarkRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetLeaveRemark(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetRemarkRp> SetCapitalRemarkAsync(List<GetRemark_PLACEResult> pDataList, string pCapitalRemarkID) {
            SetRemarkRp _rtn = new SetRemarkRp();
            if (pDataList == null || pDataList.Count == 0) {
                _rtn.msg = Share.Resources.Lang.global_msgInfoNoChange;
                return _rtn;
            }

            using (var _client = CreateClient()) {
                try {
                    SetRemarkRt _rt = new SetRemarkRt() {
                        pLst = pDataList.ToArray(),
                        bUsrId = LoginInfo.wUserId,
                        bMainCompNo = LoginInfo.wCompMainNo
                    };

                    _rt.bTraceID = Func.GenTraceID();
                    Func.NLog_Trace("SetCapitalRemarkAsync", _rt.bTraceID + " PopID " + pCapitalRemarkID);

                    _rtn = await _client.SetCapitalRemarkAsync(_rt);

                    Func.NLog_Trace("SetCapitalRemarkAsync", _rt.bTraceID + " PopID " + pCapitalRemarkID, false);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetRemarkRp> SetLeaveRemarkAsync(List<GetRemark_PLACEResult> pDataList, string pLeaveRemarkID) {
            SetRemarkRp _rtn = new SetRemarkRp();
            if (pDataList == null || pDataList.Count == 0) {
                _rtn.msg = Share.Resources.Lang.global_msgInfoNoChange;
                return _rtn;
            }

            using (var _client = CreateClient()) {
                try {
                    SetRemarkRt _rt = new SetRemarkRt() {
                        pLst = pDataList.ToArray(),
                        bUsrId = LoginInfo.wUserId,
                        bMainCompNo = LoginInfo.wCompMainNo
                    };

                    _rt.bTraceID = Func.GenTraceID();
                    Func.NLog_Trace("SetLeaveRemarkAsync", _rt.bTraceID + " PopID " + pLeaveRemarkID);

                    _rtn = await _client.SetLeaveRemarkAsync(_rt);

                    Func.NLog_Trace("SetLeaveRemarkAsync", _rt.bTraceID + " PopID " + pLeaveRemarkID, false);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetFloorPlanRp> GetFloorPlan(int pCompNo, string pCageCodeIn, string pType, string pSeatType, bool pIsShowPlaceSeat, int pPageSize, int pPageNum) {
            GetFloorPlanRp _rtn = new GetFloorPlanRp();
            using (var _client = CreateClient()) {
                try {
                    GetFloorPlanRt _rt = new GetFloorPlanRt() {
                        pCompNo = pCompNo,
                        pCageCodeIn = pCageCodeIn,
                        pType = pType,
                        pSeatType = pSeatType,
                        pIsShowPlaceSeat = pIsShowPlaceSeat,
                        pIsShowCustInTable = true,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetFloorPlanAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetFloorPlanRp> SetFloorPlan(List<GetFloorPlanResult> pDataList) {
            SetFloorPlanRp _rtn = new SetFloorPlanRp();
            if (pDataList == null || pDataList.Count == 0) {
                _rtn.msg = Share.Resources.Lang.global_msgInfoNoChange;
                return _rtn;
            }

            using (var _client = CreateClient()) {
                try {
                    SetFloorPlanRt _rt = new SetFloorPlanRt() {
                        pLst = pDataList.ToArray(),
                        bUsrId = LoginInfo.wUserId,
                        bMainCompNo = LoginInfo.wCompMainNo
                    };
                    _rtn = await _client.SetFloorPlanAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetFloorPlanSeatRp> SetFloorPlanSeat(List<FloorPlanSeatModel> pDataList) {
            SetFloorPlanSeatRp _rtn = new SetFloorPlanSeatRp();
            if (pDataList == null || pDataList.Count == 0) {
                _rtn.msg = Share.Resources.Lang.global_msgInfoNoChange;
                return _rtn;
            }

            using (var _client = CreateClient()) {
                try {
                    SetFloorPlanSeatRt _rt = new SetFloorPlanSeatRt() {
                        pLst = pDataList.ToArray(),
                        bUsrId = LoginInfo.wUserId,
                        bMainCompNo = LoginInfo.wCompMainNo
                    };
                    _rtn = await _client.SetFloorPlanSeatAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<string> SetTableTran(GetTableDtl_ByRowIdResult pData, ActionType pActionType) {
            string _rtn = "";
            using (var _client = CreateClient()) {
                try {
                    SetTableTranRt _rt = new SetTableTranRt() {
                        pData = new GetTableDtl_ByRowIdResult[] { pData },
                        bActionType = (pActionType == ActionType.INSERT ? 'I' : pActionType == ActionType.EDIT ? 'U' : 'D'),
                        bUsrId = LoginInfo.wUserId,
                        bMainCompNo = LoginInfo.wCompMainNo
                    };
                    _rtn = await _client.SetTableTranAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCompTableRp> GetCompTable(int pCompNo, string pCageCodeIn, string pStatus, int pPageSize, int pPageNum) {
            GetCompTableRp _rtn = new GetCompTableRp();
            using (var _client = CreateClient()) {
                try {
                    GetCompTableRt _rt = new GetCompTableRt() {
                        pCompNo = pCompNo,
                        bCageCodeIn = pCageCodeIn,
                        pStatus = pStatus,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetCompTableAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetRemarkRp> GetRemarkAsync(long? pCustWinLossTranRID, string pRemarkType, string pInputType, int pPageSize, int pPageNum) {
            List<Task> _taskLst = new List<Task>();
            GetRemarkRp _rtn = new GetRemarkRp();
            GetRemarkRp _rtnOffline = new GetRemarkRp();
            using (var _client = CreateClient()) {
                try {
                    GetRemarkRt _rt = new GetRemarkRt() {
                        pCustWinLossTranRID = pCustWinLossTranRID,
                        pRemarkType = pRemarkType,
                        pInputType = pInputType,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };

                    _taskLst.Add(Task.Run(async () => await _client.GetRemarkAsync(_rt)));

                    //RollsMary 3.5 offline
                    if (LoginInfo.wIsOffline) {
                        _rt.bIsOffline = LoginInfo.wIsOffline;
                        _taskLst.Add(Task.Run(async () => await _client.GetRemarkAsync(_rt)));
                    }

                    Task.WaitAll(_taskLst.ToArray());

                    _rtn = ((Task<GetRemarkRp>)_taskLst[0]).Result;

                    if (LoginInfo.wIsOffline) {
                        _rtnOffline = ((Task<GetRemarkRp>)_taskLst[1]).Result;

                        if (_rtn.wLst != null && _rtn.wLst.Count() > 0) {
                            _rtn.wLst = _rtn.wLst.Union(_rtnOffline.wLst).OrderBy(q => q.wDate).OrderByDescending(q => q.wSeqNo).ToArray();
                        } else {
                            _rtn.wLst = _rtnOffline.wLst;
                        }
                        _rtn.wRecordCount = _rtn.wLst.Count();
                        _rtn.wLst.Select(q => { q.wCnt = _rtn.wRecordCount; return q; }).ToList();
                        if (_rtn.msg == "OK" && _rtnOffline.msg != "OK") {
                            _rtn.msg = _rtnOffline.msg;
                            _rtn.msgInfo = _rtnOffline.msgInfo;
                        }
                    }

                    //_rtn = await _client.GetRemarkAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetRemarkRp GetRemark(long? pCustWinLossTranRID, string pRemarkType, string pInputType, int pPageSize, int pPageNum) {
            List<Task> _taskLst = new List<Task>();
            GetRemarkRp _rtn = new GetRemarkRp();
            GetRemarkRp _rtnOffline = new GetRemarkRp();
            using (var _client = CreateClient()) {
                try {
                    GetRemarkRt _rt = new GetRemarkRt() {
                        pCustWinLossTranRID = pCustWinLossTranRID,
                        pRemarkType = pRemarkType,
                        pInputType = pInputType,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };

                    _taskLst.Add(Task.Run(() => _client.GetRemark(_rt)));

                    //RollsMary 3.5 offline
                    if (LoginInfo.wIsOffline) {
                        _rt.bIsOffline = LoginInfo.wIsOffline;
                        _taskLst.Add(Task.Run(() => _client.GetRemark(_rt)));
                    }

                    Task.WaitAll(_taskLst.ToArray());

                    _rtn = ((Task<GetRemarkRp>)_taskLst[0]).Result;

                    if (LoginInfo.wIsOffline) {
                        _rtnOffline = ((Task<GetRemarkRp>)_taskLst[1]).Result;

                        if (_rtn.wLst != null && _rtn.wLst.Count() > 0) {
                            _rtn.wLst = _rtn.wLst.Union(_rtnOffline.wLst).OrderBy(q => q.wDate).OrderByDescending(q => q.wSeqNo).ToArray();
                        } else {
                            _rtn.wLst = _rtnOffline.wLst;
                        }
                        _rtn.wRecordCount = _rtn.wLst.Count();
                        _rtn.wLst.Select(q => { q.wCnt = _rtn.wRecordCount; return q; }).ToList();
                        if (_rtn.msg == "OK" && _rtnOffline.msg != "OK") {
                            _rtn.msg = _rtnOffline.msg;
                            _rtn.msgInfo = _rtnOffline.msgInfo;
                        }
                    }

                    //_rtn = _client.GetRemark(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustomerByAgentCodeInRp> GetCustomerByAgentCodeIn(string pAgentCodeIn, string pRollTranNo, string pGroup, int pPageSize, int pPageNum) {
            GetCustomerByAgentCodeInRp _rtn = new GetCustomerByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    GetCustomerByAgentCodeInRt _rt = new GetCustomerByAgentCodeInRt() {
                        pAgentCodeIn = pAgentCodeIn,
                        pRollTranNo = pRollTranNo,
                        pGroup = pGroup,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetCustomerByAgentCodeInAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetBPlayTranDtlRp> GetBPlayTranDtl(string pAgentCodeIn, string pBPlayTranRefNo, int pPageSize, int pPageNum) {
            GetBPlayTranDtlRp _rtn = new GetBPlayTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    GetBPlayTranDtlRt _rt = new GetBPlayTranDtlRt() {
                        pAgentCodeIn = pAgentCodeIn,
                        pBPlayTranRefNo = pBPlayTranRefNo,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetBPlayTranDtlAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetBPlayTranAgentRp> GetBPlayTranAgent(string pAgentCodeIn, long pTranRID, int pPageSize, int pPageNum) {
            GetBPlayTranAgentRp _rtn = new GetBPlayTranAgentRp();
            using (var _client = CreateClient()) {
                try {
                    GetBPlayTranAgentRt _rt = new GetBPlayTranAgentRt() {
                        pAgentCodeIn = pAgentCodeIn,
                        pTranRID = pTranRID,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    };
                    _rtn = await _client.GetBPlayTranAgentAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetTable_ByRowIdRp> GetTable_ByRowId(GetByRowIdRt pRt) {
            GetTable_ByRowIdRp _rp = new GetTable_ByRowIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetTable_ByRowIdAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<OnlyMsgRp> SetTable(SetTableRt pRt) {
            OnlyMsgRp _rp = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetTableAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<GetTableSummary_ByCompNoRp> GetTableSummary_ByCompNo(GetByRowIdRt pRt) {
            GetTableSummary_ByCompNoRp _rp = new GetTableSummary_ByCompNoRp();
            try {
                using (var _client = CreateClient()) {
                    _rp = await _client.GetTableSummary_ByCompNoAsync(pRt);
                }
            } catch (Exception _ex) {
                throw _ex;
            }

            return _rp;
        }

        public async Task<GenAccessTokenRp> GenAccessToken(string pParam) {
            GenAccessTokenRp _rtn = new GenAccessTokenRp();
            using (var _client = CreateClient()) {
                try {
                    GenAccessTokenRt _rt = new GenAccessTokenRt() { pParam = pParam, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp, bMainCompNo = LoginInfo.wCompMainNo };
                    _rtn = await _client.GenAccessTokenAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetExcelExportRp> GetExcelExport(string pToken) {
            GetExcelExportRp _rtn = new GetExcelExportRp();
            try {
                using (var _client = CreateClient()) {
                    GetExcelExportRt _rt = new GetExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.ExcelExportAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }

            return _rtn;
        }

        public GetMCustomerTelbLogBySessionIDRp GetMCustomerTelbLogBySessionID(GetMCustomerTelbLogBySessionIDRt pRt) {
            GetMCustomerTelbLogBySessionIDRp _rtn = new GetMCustomerTelbLogBySessionIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetMCustomerTelbLogBySessionID(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetIOUByRollTranNo_PLACERp> GetIOUByRollTranNo_PLACE(string pRollTranNo) {
            GetIOUByRollTranNo_PLACERp _rtn = new GetIOUByRollTranNo_PLACERp();
            try {
                using (var _client = CreateClient()) {
                    GetIOUByRollTranNo_PLACERt _rt = new GetIOUByRollTranNo_PLACERt();
                    _rt.pRollTranNo = pRollTranNo;
                    _rtn = await _client.GetIOUByRollTranNo_PLACEAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }

            return _rtn;
        }

        public GetCustTotalWinLossByRollTranNo_PLACERp GetCustTotalWinLossByRollTranNo_PLACE(string pRollTranNo) {
            GetCustTotalWinLossByRollTranNo_PLACERp _rtn = new GetCustTotalWinLossByRollTranNo_PLACERp();
            try {
                using (var _client = CreateClient()) {
                    GetCustTotalWinLossByRollTranNo_PLACERt _rt = new GetCustTotalWinLossByRollTranNo_PLACERt();
                    _rt.pRollTranNo = pRollTranNo;
                    _rtn = _client.GetCustTotalWinLossByRollTranNo_PLACE(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }

            return _rtn;
        }

        public CheckPlaceShiftRp CheckPlaceShift(CheckPlaceShiftRt pRt) {
            CheckPlaceShiftRp _rtn = new CheckPlaceShiftRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = _client.CheckPlaceShift(pRt);
                }
            } catch (Exception ex) {
                throw ex;
            }

            return _rtn;
        }

        public async Task<GetOperateTranDtl_PLACERp> GetOperateTranDtl_PLACE(GetOperateTranDtl_PLACERt pRt) {
            GetOperateTranDtl_PLACERp _rp = new GetOperateTranDtl_PLACERp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTranDtl_PLACEAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<SetProcessOperatingApprovalRp> SetProcessOperatingApproval(SetProcessOperatingApprovalRt pRt) {
            SetProcessOperatingApprovalRp _rp = new SetProcessOperatingApprovalRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetProcessOperatingApprovalAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<GetCustWinLossTranByCustomerRp> GetCustWinLossTranByCustomerAsync(GetCustWinLossTranByCustomerRt pRt) {
            GetCustWinLossTranByCustomerRp _rp = new GetCustWinLossTranByCustomerRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetCustWinLossTranByCustomerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public GetCustWinLossTranByCustomerRp GetCustWinLossTranByCustomer(GetCustWinLossTranByCustomerRt pRt) {
            List<Task> _taskLst = new List<Task>();
            GetCustWinLossTranByCustomerRp _rp = new GetCustWinLossTranByCustomerRp();
            GetCustWinLossTranByCustomerRp _rpOffline = new GetCustWinLossTranByCustomerRp();
            using (var _client = CreateClient()) {
                try {
                    //_rp = _client.GetCustWinLossTranByCustomer(pRt);

                    _taskLst.Add(Task.Run(() => _client.GetCustWinLossTranByCustomer(pRt)));

                    //RollsMary 3.5 offline
                    if (LoginInfo.wIsOffline) {
                        pRt.bIsOffline = LoginInfo.wIsOffline;
                        _taskLst.Add(Task.Run(() => _client.GetCustWinLossTranByCustomer(pRt)));
                    }

                    Task.WaitAll(_taskLst.ToArray());

                    _rp = ((Task<GetCustWinLossTranByCustomerRp>)_taskLst[0]).Result;

                    if (LoginInfo.wIsOffline) {
                        _rpOffline = ((Task<GetCustWinLossTranByCustomerRp>)_taskLst[1]).Result;

                        if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                            _rp.wLst = _rp.wLst.Union(_rpOffline.wLst).ToArray();
                        } else {
                            _rp.wLst = _rpOffline.wLst;
                        }
                        _rp.wRecordCount = _rp.wLst.Count();
                        if (_rp.msg == "OK" && _rpOffline.msg != "OK") {
                            _rp.msg = _rpOffline.msg;
                            _rp.msgInfo = _rpOffline.msgInfo;
                        }
                    }

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<GetCustomerCountTelebetTranRp> GetCustomerCountTelebetTran(GetCustomerCountTelebetTranRt pRt) {
            GetCustomerCountTelebetTranRp _rtnList = new GetCustomerCountTelebetTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetCustomerCountTelebetTranAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtnList;
        }

        public async Task<GetPlaceNotifyTranLstRp> GetPlaceNotifyTranLst(GetPlaceNotifyTranLstRt pRt) {
            GetPlaceNotifyTranLstRp _rtn = new GetPlaceNotifyTranLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPlaceNotifyTranLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetPlaceNotifyTranMDLstRp> GetPlaceNotifyTranMDLst(GetPlaceNotifyTranLstRt pRt) {
            GetPlaceNotifyTranMDLstRp _rtn = new GetPlaceNotifyTranMDLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPlaceNotifyTranMDLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetPlaceNotifyTranRp> SetPlaceNotifyTran(SetPlaceNotifyTranRt pRt) {
            SetPlaceNotifyTranRp _rp = new SetPlaceNotifyTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetPlaceNotifyTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<GetCustWinLossStaffRp> GetCustWinLossStaffAsync(GetCustWinLossStaffRt pRt) {
            GetCustWinLossStaffRp _rtn = new GetCustWinLossStaffRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustWinLossStaffAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetCustWinLossStaffRp GetCustWinLossStaff(GetCustWinLossStaffRt pRt) {
            List<Task> _taskLst = new List<Task>();
            GetCustWinLossStaffRp _rtn = new GetCustWinLossStaffRp();
            GetCustWinLossStaffRp _rtnOffline = new GetCustWinLossStaffRp();
            using (var _client = CreateClient()) {
                try {

                    _taskLst.Add(Task.Run(() => _client.GetCustWinLossStaff(pRt)));

                    //RollsMary 3.5 offline
                    if (LoginInfo.wIsOffline) {
                        pRt.bIsOffline = LoginInfo.wIsOffline;
                        _taskLst.Add(Task.Run(() => _client.GetCustWinLossStaff(pRt)));
                    }

                    Task.WaitAll(_taskLst.ToArray());

                    _rtn = ((Task<GetCustWinLossStaffRp>)_taskLst[0]).Result;

                    if (LoginInfo.wIsOffline) {
                        _rtnOffline = ((Task<GetCustWinLossStaffRp>)_taskLst[1]).Result;

                        if (_rtn.wLst != null && _rtn.wLst.Count() > 0) {
                            _rtn.wLst = _rtn.wLst.Union(_rtnOffline.wLst).OrderByDescending(q => q.RowID).ToArray();
                        } else {
                            _rtn.wLst = _rtnOffline.wLst;
                        }
                        _rtn.wRecordCount = _rtn.wLst.Count();
                        if (_rtn.msg == "OK" && _rtnOffline.msg != "OK") {
                            _rtn.msg = _rtnOffline.msg;
                            _rtn.msgInfo = _rtnOffline.msgInfo;
                        }
                    }

                    //_rtn = _client.GetCustWinLossStaff(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetCustWinLossStaffRp> SetCustWinLossStaff(SetCustWinLossStaffRt pRt) {
            SetCustWinLossStaffRp _rp = new SetCustWinLossStaffRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetCustWinLossStaffAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<GetShiftUser_PlaceFollowRp> GetShiftUser_PlaceFollow(GetShiftUser_PlaceFollowRt pRt) {
            GetShiftUser_PlaceFollowRp _rtn = new GetShiftUser_PlaceFollowRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShiftUser_PlaceFollowAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAllShiftUser_PlaceRp> GetAllShiftUser_Place(GetAllShiftUser_PlaceRt pRt) {
            GetAllShiftUser_PlaceRp _rtn = new GetAllShiftUser_PlaceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAllShiftUser_PlaceAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCompWinLossTranRp> GetCompWinLossTranAsync(GetCompWinLossTranRt pRt) {
            GetCompWinLossTranRp _rtn = new GetCompWinLossTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompWinLossTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCompWinLossTranDtl_ByCompWLTranRIDRp> GetCompWinLossTranDtl_ByCompWLTranRIDAsync(GetCompWinLossTranDtl_ByCompWLTranRIDRt pRt) {
            GetCompWinLossTranDtl_ByCompWLTranRIDRp _rtn = new GetCompWinLossTranDtl_ByCompWLTranRIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompWinLossTranDtl_ByCompWLTranRIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<string> SetCompWinLossTranDtlAsync(SetCompWinLossTranDtlRt pRt) {
            //SetCustWinLossStaffRp _rp = new SetCustWinLossStaffRp();
            string _rtnMsg = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnMsg = await _client.SetCompWinLossTranDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtnMsg;
        }

        public string GetCapitalLeaveAmt(long pCustWinLossRID, List<GetRemark_PLACEResult> pCapitalRemarkChangeList, List<GetRemark_PLACEResult> pLeaveRemarkChangeList, ref decimal pCapitalRemarkAmt, ref decimal pLeaveRemarkAmt, ref decimal pCapitalCashAmt, bool pIsOffline = false) {
            string _rtnMsg = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnMsg = _client.GetCapitalLeaveAmt(pCustWinLossRID, pCapitalRemarkChangeList.ToArray(), pLeaveRemarkChangeList.ToArray(), ref pCapitalRemarkAmt, ref pLeaveRemarkAmt, ref pCapitalCashAmt, pIsOffline);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtnMsg;
        }

        public string GetWinLossAmt(long pRelateCustWLTranRID, long pCustWinLossRID, string pRollTranNo, ref decimal winLossAmt, bool pIsOffline = false) {
            string _rtnMsg = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnMsg = _client.GetWinLossAmt(pRelateCustWLTranRID, pCustWinLossRID, pRollTranNo, ref winLossAmt, pIsOffline);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtnMsg;
        }

        public async Task<GetLastPlaceShiftRp> GetLastPlaceShiftAsync(GetLastPlaceShiftRt pRt) {
            GetLastPlaceShiftRp _rtn = new GetLastPlaceShiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetLastPlaceShiftAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetLastPlaceShiftRp GetLastPlaceShift(GetLastPlaceShiftRt pRt) {
            GetLastPlaceShiftRp _rtn = new GetLastPlaceShiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetLastPlaceShift(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public CheckCustWinLossSeatRp CheckCustWinLossSeat(CheckCustWinLossSeatRt pRt) {
            CheckCustWinLossSeatRp _rtn = new CheckCustWinLossSeatRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = _client.CheckCustWinLossSeat(pRt);
                }
            } catch (Exception ex) {
                throw ex;
            }

            return _rtn;
        }

        public async Task<string> UpdateAgentTypeRatioAsync(UpdateAgentTypeRatioRt pRt) {
            //SetCustWinLossStaffRp _rp = new SetCustWinLossStaffRp();
            string _rtnMsg = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnMsg = await _client.UpdateAgentTypeRatioAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtnMsg;
        }

        public SetProcessCustExternalRollRp SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt) {
            SetProcessCustExternalRollRp _rtn = new SetProcessCustExternalRollRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetProcessCustExternalRoll(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetBaseRp> SetSysTable(List<GetSysTable_ByItemCode_PlaceResult> pData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSysTableAsync(new SetSysTableRt() { pData = pData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetSysTable_ByItemCode_PlaceRp GetSysTable_ByItemCode_Place(string pItemCode) {
            GetSysTable_ByItemCode_PlaceRp _rtn = new GetSysTable_ByItemCode_PlaceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSysTable_ByItemCode_Place(pItemCode);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustWinLossRelatedRp> GetCustWinLossRelated(long pRowID) {
            GetCustWinLossRelatedRp _rtn = new GetCustWinLossRelatedRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustWinLossRelatedAsync(pRowID, LoginInfo.wIsOffline);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSMSCustWinLossRemarkRp> GetSMSCustWinLossRemark(long pCustWinLossTranRID) {
            List<Task> _taskLst = new List<Task>();
            GetSMSCustWinLossRemarkRp _rtn = new GetSMSCustWinLossRemarkRp();
            GetSMSCustWinLossRemarkRp _rtnOffline = new GetSMSCustWinLossRemarkRp();
            using (var _client = CreateClient()) {
                try {
                    _taskLst.Add(Task.Run(async () => await _client.GetSMSCustWinLossRemarkAsync(pCustWinLossTranRID, true)));

                    //RollsMary 3.5 offline
                    if (LoginInfo.wIsOffline) {
                        _taskLst.Add(Task.Run(async () => await _client.GetSMSCustWinLossRemarkAsync(pCustWinLossTranRID, LoginInfo.wIsOffline)));
                    }

                    Task.WaitAll(_taskLst.ToArray());

                    _rtn = ((Task<GetSMSCustWinLossRemarkRp>)_taskLst[0]).Result;

                    if (LoginInfo.wIsOffline) {
                        _rtnOffline = ((Task<GetSMSCustWinLossRemarkRp>)_taskLst[1]).Result;

                        if (_rtn.wLst != null && _rtn.wLst.Count() > 0) {
                            _rtn.wLst = _rtn.wLst.Union(_rtnOffline.wLst).ToArray();
                            _rtn.wLst.GroupBy(q => new {
                                q.wRemarkType,
                                q.wAmtType,
                                q.wIsAddCapital,
                                q.wAction,
                                q.wInputType
                            }).Select(x => new GetSMSCustWinLossRemarkResult {
                                wRemarkType = x.Key.wRemarkType,
                                wAmtType = x.Key.wAmtType,
                                wAmt = x.Sum(a => a.wAmt),
                                wIsAddCapital = x.Key.wIsAddCapital,
                                wAction = x.Key.wAction,
                                wInputType = x.Key.wInputType
                            }).ToList();
                        } else {
                            _rtn.wLst = _rtnOffline.wLst;
                        }
                        _rtn.wRecordCount = _rtn.wLst.Count();
                        if (_rtn.msg == "OK" && _rtnOffline.msg != "OK") {
                            _rtn.msg = _rtnOffline.msg;
                            _rtn.msgInfo = _rtnOffline.msgInfo;
                        }
                    }

                    //_rtn = await _client.GetSMSCustWinLossRemarkAsync(pCustWinLossTranRID, false);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCompWinLossTranRatioRp> GetCompWinLossTranRatioAsync(GetCompWinLossTranRatioRt pRt) {
            GetCompWinLossTranRatioRp _rtn = new GetCompWinLossTranRatioRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompWinLossTranRatioAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<string> SetCompWinLossTranRatioAsync(SetCompWinLossTranRatioRt pRt) {
            string _rtn = "";
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCompWinLossTranRatioAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetMDContactNotesLstRp> GetMDContactNotesLstAsync(GetMDContactNotesLstRt pRt) {
            GetMDContactNotesLstRp _rtn = new GetMDContactNotesLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDContactNotesLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetMDContactNotesDtlLstRp> GetMDContactNotesDtlLstAsync(GetMDContactNotesDtlLstRt pRt) {
            GetMDContactNotesDtlLstRp _rtn = new GetMDContactNotesDtlLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDContactNotesDtlLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetBaseRp> SetMDContactNotesAsync(SetMDContactNotesRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetMDContactNotesAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<SetQuickTranRequestWithLoginUsrRp> SetQuickTranRequestWithLoginUsrAsync(SetQuickTranRequestWithLoginUsrRt pRt) {
            SetQuickTranRequestWithLoginUsrRp _rtn = new SetQuickTranRequestWithLoginUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetQuickTranRequestWithLoginUsrAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustomerMemberClub_CompanyRp> GetCustomerMemberClub_CompanyAsync(GetCustomerMemberClub_CompanyRt pRt) {
            GetCustomerMemberClub_CompanyRp _rtn = new GetCustomerMemberClub_CompanyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerMemberClub_CompanyAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustWinLossTableStaffLstRp> GetCustWinLossTableStaffLstAsync(GetCustWinLossTableStaffLstRt pRt) {
            GetCustWinLossTableStaffLstRp _rtn = new GetCustWinLossTableStaffLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustWinLossTableStaffLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetCustWinLossTableStaffRp> SetCustWinLossTableStaff(SetCustWinLossTableStaffRt pRt) {
            SetCustWinLossTableStaffRp _rp = new SetCustWinLossTableStaffRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetCustWinLossTableStaffAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<SetBaseRp> UpdateCustWinLossRemark_CopyAll(UpdateCustWinLossRemark_CopyAllRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.UpdateCustWinLossRemark_CopyAllAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<SetBaseRp> SetProcessMDContactNotes(SetProcessMDContactNotesRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetProcessMDContactNotesAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }


        public async Task<GetRollTranInForPlaceByCageV2Rp> GetRollTranInForPlaceByCageV2(GetRollTranInForPlaceByCageV2Rt pRt) {
            GetRollTranInForPlaceByCageV2Rp _rtn = new GetRollTranInForPlaceByCageV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollTranInForPlaceByCageV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustWinLossTranByCompV2Rp> GetCustWinLossTranByCompV2(GetCustWinLossTranByCompV2Rt pRt) {
            GetCustWinLossTranByCompV2Rp _rtn = new GetCustWinLossTranByCompV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustWinLossTranByCompV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentTripDtlByTranRp> GetAgentTripDtlByTranAsync(GetAgentTripDtlByTranRt pRt) {
            GetAgentTripDtlByTranRp _rtn = new GetAgentTripDtlByTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentTripDtlByTranAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetRollTranPlaceAgentPhotoRp> GetRollTranPlaceAgentPhoto(GetRollTranInForPlaceByCageV2Rt pRt) {
            GetRollTranPlaceAgentPhotoRp _rtn = new GetRollTranPlaceAgentPhotoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollTranPlaceAgentPhotoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollTranDtlByTranV2Rp> GetRollTranDtlByTranV2(GetRollTranDtlByTranV2Rt pRt) {
            List<Task> _taskLst = new List<Task>();
            GetRollTranDtlByTranV2Rp _rtn = new GetRollTranDtlByTranV2Rp();
            GetRollTranDtlByTranV2Rp _rtnOffline = new GetRollTranDtlByTranV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _taskLst.Add(Task.Run(async () => await _client.GetRollTranDtlByTranV2Async(pRt)));

                    //RollsMary 3.5 offline
                    if (LoginInfo.wIsOffline) {
                        pRt.bIsOffline = LoginInfo.wIsOffline;
                        _taskLst.Add(Task.Run(async () => await _client.GetRollTranDtlByTranV2Async(pRt)));
                    }

                    Task.WaitAll(_taskLst.ToArray());

                    _rtn = ((Task<GetRollTranDtlByTranV2Rp>)_taskLst[0]).Result;

                    if (LoginInfo.wIsOffline) {
                        _rtnOffline = ((Task<GetRollTranDtlByTranV2Rp>)_taskLst[1]).Result;

                        if (_rtn.wLst != null && _rtn.wLst.Count() > 0) {
                            _rtn.wLst = _rtn.wLst.Union(_rtnOffline.wLst).OrderByDescending(q => q.wRollDateTime).ToArray();
                        } else {
                            _rtn.wLst = _rtnOffline.wLst;
                        }
                        _rtn.wRecordCount = _rtn.wLst.Count();
                        if (_rtn.msg == "OK" && _rtnOffline.msg != "OK") {
                            _rtn.msg = _rtnOffline.msg;
                            _rtn.msgInfo = _rtnOffline.msgInfo;
                        }
                    }

                    //_rtn = await _client.GetRollTranDtlByTranV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }



        public async Task<GetAgentTripListByRollInTimeRp> GetAgentTripListByRollInTime(GetAgentTripListByRollInTimeRt pRt) {
            GetAgentTripListByRollInTimeRp _rtn = new GetAgentTripListByRollInTimeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentTripListByRollInTimeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetProcessTrip(SetProcessTripRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetProcessTripAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<SetBaseRp> SetProcessWinLoss_MDTravelMeetUp(SetProcessWinLoss_MDTravelMeetUpRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetProcessWinLoss_MDTravelMeetUpAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<GetMDContactNotesByRollTranNoRp> GetMDContactNotesByRollTranNo(GetMDContactNotesByRollTranNoRt pRt) {
            GetMDContactNotesByRollTranNoRp _rtn = new GetMDContactNotesByRollTranNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDContactNotesByRollTranNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }



        public async Task<GetMDBossPhoto_ByAgentCodeInRp> GetMDBossPhoto_ByAgentCodeIn(GetMDBossPhoto_ByAgentCodeInRt pRt) {
            GetMDBossPhoto_ByAgentCodeInRp _rtn = new GetMDBossPhoto_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDBossPhoto_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustWinLossTranLogRp> GetCustWinLossTranLog(GetCustWinLossTranLogRt pRt) {
            GetCustWinLossTranLogRp _rtn = new GetCustWinLossTranLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustWinLossTranLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetFollowTeamMember_ByAgentCodeInRp> GetFollowTeamMember_ByAgentCodeIn(GetFollowTeamMember_ByAgentCodeInRt pRt) {
            GetFollowTeamMember_ByAgentCodeInRp _rtn = new GetFollowTeamMember_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFollowTeamMember_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetAgentTypeRatioRp> GetAgentTypeRatio(GetAgentTypeRatioRt pRt) {
            GetAgentTypeRatioRp _rtn = new GetAgentTypeRatioRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentTypeRatioAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetAgent_ByKeyRp> GetAgent_ByKey(long? RowID, string agentCode = null) {
            GetAgent_ByKeyRp _rtn = new GetAgent_ByKeyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgent_ByKeyAsync(new GetAgentByKeyRt() { RowID = RowID, AgentCodeIn = agentCode, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetAgentRp> SetAgent(List<GetAgent_ByKeyResult> pCustomerData, List<GetUsrSMSTel_ByUserResult> pUsrSMSTelData, List<GetUsrSMSGroupSetResult> pUsrSMSGroupSetData, char pActionType) {
            SetAgentRp _rtn = new SetAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentAsync(new SetAgentRt() {
                        bIsOperateNewDbFlow = LoginInfo.wIsOperateNewDbFlow,
                        pAgentLstData = pCustomerData.ToArray(),
                        pUsrSMSTelData = pUsrSMSTelData.ToArray(),
                        pUsrSMSGroupSetData = pUsrSMSGroupSetData.ToArray(),
                        bActionType = pActionType,
                        bMainCompNo = LoginInfo.wCompMainNo
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentAuthByCodeInRp> GetAgentAuthByCodeInAsync(GetAgentAuthByCodeInRt pRt) {
            GetAgentAuthByCodeInRp _rtn = new GetAgentAuthByCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentAuthByCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDocumentByGuidRp> GetDocumentByGuidAsync(GetDocumentByGuidRt pRt) {
            GetDocumentByGuidRp _rtn = new GetDocumentByGuidRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetDocumentByGuidAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentFollowMD_ByAgentCodeInRp> GetAgentFollowMD_ByAgentCodeInAsync(GetAgentFollowMD_ByAgentCodeInRt pRt) {
            GetAgentFollowMD_ByAgentCodeInRp _rtn = new GetAgentFollowMD_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentFollowMD_ByAgentCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }


        public void Add_ErrorLog(Add_ErrorLogRt pRt) {

            using (var _client = CreateClient()) {
                try {

                    _client.Add_ErrorLog(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

        }

        public async Task<GetSMSCustWinLossTripRp> GetSMSCustWinLossTripAsync(GetSMSCustWinLossTripRt pRt) {
            GetSMSCustWinLossTripRp _rtn = new GetSMSCustWinLossTripRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetSMSCustWinLossTripAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMDContactNotesAgentTypeRatioRp> GetMDContactNotesAgentTypeRatioAsync(GetMDContactNotesAgentTypeRatioRt pRt) {
            GetMDContactNotesAgentTypeRatioRp _rtn = new GetMDContactNotesAgentTypeRatioRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetMDContactNotesAgentTypeRatioAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }


    }
}