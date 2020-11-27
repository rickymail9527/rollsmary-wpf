using System;
using System.Collections.Generic;
using System.Linq;
using System.ServiceModel;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Data.Infos.Place;
using RollsMary.Data.Infos.Base;
using RollsMary.Data.RequestModels.Place;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Place;

namespace RollsMary.Wcf.Services {
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class PlaceService : IPlaceService {
        public GetCustWinLossTranByCompRp GetCustWinLossTranByComp(GetCustWinLossTranByCompRt pRt) {
            GetCustWinLossTranByCompRp _rp = new GetCustWinLossTranByCompRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustWinLossTranByComp(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranInForPlaceByCageRp GetRollTranInForPlaceByCage(GetRollTranInForPlaceByCageRt pRt) {
            GetRollTranInForPlaceByCageRp _rp = new GetRollTranInForPlaceByCageRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetRollTranInForPlaceByCage(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranDtlByTranRp GetRollTranDtlByTran(GetRollTranDtlByTranRt pRt) {
            GetRollTranDtlByTranRp _rp = new GetRollTranDtlByTranRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetRollTranDtlByTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOURp GetIOU(GetIOURt pRt) {
            GetIOURp _rp = new GetIOURp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetIOU(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTableSummaryRp GetTableSummary(RollsMary.Data.RequestModels.OnlyBaseRt pRt) {
            GetTableSummaryRp _rp = new GetTableSummaryRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetTableSummary(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetFinanceAppsCageInfoRp GetFinanceAppsCageInfo(GetFinanceAppsCageInfoRt pRt) {
            GetFinanceAppsCageInfoRp _rp = new GetFinanceAppsCageInfoRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetFinanceAppsCageInfo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public RollsMary.Wcf.ResponseModels.Base.GetLookUpItemListByTypesRp GetLookUpItemListByTypes(RollsMary.Data.RequestModels.Base.GetLookUpItemListByTypesRt pRt) {
            RollsMary.Wcf.ResponseModels.Base.GetLookUpItemListByTypesRp _rp = new RollsMary.Wcf.ResponseModels.Base.GetLookUpItemListByTypesRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wResult = _info.GetLookUpItemListByTypes(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wResult.Sum(r => r.Value.Count);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }


        public GetFinanceAppsCage_ByRowIdRp GetFinanceAppsCage_ByRowId(Data.RequestModels.GetByRowIdRt pRt) {
            GetFinanceAppsCage_ByRowIdRp _rp = new GetFinanceAppsCage_ByRowIdRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetFinanceAppsCage_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetFinanceAppsCageInfoRp SetFinanceAppsCageInfo(SetFinanceAppsCageInfoRt pRt) {
            SetFinanceAppsCageInfoRp _rp = new SetFinanceAppsCageInfoRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.SetFinanceAppsCageInfo(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }




        public GetTableRp GetTable(GetTableRt pRt) {
            GetTableRp _rp = new GetTableRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetTable(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTableDtl_ByRowIdRp GetTableDtl_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetTableDtl_ByRowIdRp _rp = new GetTableDtl_ByRowIdRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wResult = _info.GetTableDtl_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public GetTableDtl_ByTableCodeInRp GetTableDtl_ByTableCodeIn(GetTableDtl_ByTableCodeInRt pRt) {
            GetTableDtl_ByTableCodeInRp _rp = new GetTableDtl_ByTableCodeInRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetTableDtl_ByTableCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetTableTran(SetTableTranRt pRt) {
            int? _errCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rtn = _info.SetTableTran(pRt, ref _errCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public GetCustomerRp GetCustomer(GetCustomerRt pRt) {
            GetCustomerRp _rp = new GetCustomerRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustomer(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustWinLossRp GetCustWinLoss(GetCustWinLossRt pRt) {
            GetCustWinLossRp _rp = new GetCustWinLossRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustWinLoss(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCustWinLossRp SetCustWinLoss(SetCustWinLossRt pRt) {
            SetCustWinLossRp _rp = new SetCustWinLossRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wCustWinLossRowID = _info.SetCustWinLoss(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetRemarkRp SetCapitalRemark(SetRemarkRt pRt) {
            SetRemarkRp _rp = new SetRemarkRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _info.SetRemark(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetRemarkRp SetLeaveRemark(SetRemarkRt pRt) {
            SetRemarkRp _rp = new SetRemarkRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _info.SetRemark(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetFloorPlanRp GetFloorPlan(GetFloorPlanRt pRt) {
            GetFloorPlanRp _rp = new GetFloorPlanRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetFloorPlan(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetFloorPlanRp SetFloorPlan(SetFloorPlanRt pRt) {
            SetFloorPlanRp _rp = new SetFloorPlanRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _info.SetFloorPlan(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetFloorPlanSeatRp SetFloorPlanSeat(SetFloorPlanSeatRt pRt) {
            SetFloorPlanSeatRp _rp = new SetFloorPlanSeatRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _info.SetFloorPlanSeat(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetPlaceShiftRp SetPlaceShift(SetPlaceShiftRt pRt) {
            SetPlaceShiftRp _rp = new SetPlaceShiftRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wShiftDate = _info.SetPlaceShift(pRt, ref _errCode, ref _msg);

                //Call SCM to Pass place shift date time
                _info.CallSCMZoneDayCutOff(pRt.pCompNo, pRt.pCageCodeIn);

                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetPlaceShiftRp GetPlaceShift(GetPlaceShiftRt pRt) {
            GetPlaceShiftRp _rp = new GetPlaceShiftRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetPlaceShift(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetPlaceQuitRollTranRp SetPlaceQuitRollTran(SetPlaceQuitRollTranRt pRt) {
            SetPlaceQuitRollTranRp _rp = new SetPlaceQuitRollTranRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                PlaceInfo _info = new PlaceInfo();
                _info.SetPlaceQuitRollTran(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetRollTranSMSStatusRp SetRollTranSMSStatus(SetRollTranSMSStatusRt pRt) {
            SetRollTranSMSStatusRp _rp = new SetRollTranSMSStatusRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                PlaceInfo _info = new PlaceInfo();
                _info.SetRollTranSMSStatus(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetSMSTableRollRp SetSMSTableRoll(SetSMSTableRollRt pRt) {
            SetSMSTableRollRp _rp = new SetSMSTableRollRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.SetSMSTableRoll(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRemarkRp GetRemark(GetRemarkRt pRt) {
            GetRemarkRp _rp = new GetRemarkRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetRemark(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomerByAgentCodeInRp GetCustomerByAgentCodeIn(GetCustomerByAgentCodeInRt pRt) {
            GetCustomerByAgentCodeInRp _rp = new GetCustomerByAgentCodeInRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustomerByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustWinLossRemarkRp GetCustWinLossRemark(GetCustWinLossRemarkRt pRt) {
            GetCustWinLossRemarkRp _rp = new GetCustWinLossRemarkRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustWinLossRemark(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTableStatusRp GetTableStatus(GetTableStatusRt pRt) {
            GetTableStatusRp _rp = new GetTableStatusRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetTableStatus(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayTranDtlRp GetBPlayTranDtl(GetBPlayTranDtlRt pRt) {
            GetBPlayTranDtlRp _rp = new GetBPlayTranDtlRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetBPlayTranDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayTranAgentRp GetBPlayTranAgent(GetBPlayTranAgentRt pRt) {
            GetBPlayTranAgentRp _rp = new GetBPlayTranAgentRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetBPlayTranAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCompTableRp GetCompTable(GetCompTableRt pRt) {
            GetCompTableRp _rp = new GetCompTableRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCompTable(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTable_ByRowIdRp GetTable_ByRowId(Data.RequestModels.GetByRowIdRt pRt) {
            GetTable_ByRowIdRp _rp = new GetTable_ByRowIdRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetTable_ByRowId(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTableRp SetTable(SetTableRt pRt) {
            SetTableRp _rp = new SetTableRp();
            int? _errCode = 0;
            string _msg = string.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.SetTable(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetSysTable_ByItemCode_PlaceRp GetSysTable_ByItemCode_Place(string pItemCode) {
            GetSysTable_ByItemCode_PlaceRp _rp = new GetSysTable_ByItemCode_PlaceRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetSysTable_ByItemCode_Place(pItemCode, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetTableSummary_ByCompNoRp GetTableSummary_ByCompNo(Data.RequestModels.GetByRowIdRt pRt) {
            GetTableSummary_ByCompNoRp _rp = new GetTableSummary_ByCompNoRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetTableSummary_ByCompNo(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt) {
            ResponseModels.GenAccessTokenRp _rp = new ResponseModels.GenAccessTokenRp();
            try {
                if (string.IsNullOrEmpty(rt.pParam)) {
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());
                }

                RollsMary.Data.Infos.UtilInfo _info = new RollsMary.Data.Infos.UtilInfo();
                string _msg = string.Empty;
                _rp.bToken = _info.GenAccessToken(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

                return _rp;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                Data.AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }

            return _rp;
        }

        public ResponseModels.Report.GetExcelExportRp ExcelExport(Data.RequestModels.GetExcelExportRt rt) {
            ResponseModels.Report.GetExcelExportRp _rp = new ResponseModels.Report.GetExcelExportRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new Data.Infos.ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                Data.AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                Data.AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = Data.AcsUtils.GetExceptionMsg(_ex);
            }

            return _rp;
        }

        public GetMCustomerTelbLogBySessionIDRp GetMCustomerTelbLogBySessionID(GetMCustomerTelbLogBySessionIDRt pRt) {
            GetMCustomerTelbLogBySessionIDRp _rp = new GetMCustomerTelbLogBySessionIDRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetMCustomerTelbLogBySessionID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUByRollTranNo_PLACERp GetIOUByRollTranNo_PLACE(GetIOUByRollTranNo_PLACERt pRt) {
            GetIOUByRollTranNo_PLACERp _rp = new GetIOUByRollTranNo_PLACERp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetIOUByRollTranNo_PLACE(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustTotalWinLossByRollTranNo_PLACERp GetCustTotalWinLossByRollTranNo_PLACE(GetCustTotalWinLossByRollTranNo_PLACERt pRt) {
            GetCustTotalWinLossByRollTranNo_PLACERp _rp = new GetCustTotalWinLossByRollTranNo_PLACERp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustTotalWinLossByRollTranNo_PLACE(pRt, ref _msg);
                _rp.wData = _rp.wLst.FirstOrDefault();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public CheckPlaceShiftRp CheckPlaceShift(CheckPlaceShiftRt pRt) {
            CheckPlaceShiftRp _rp = new CheckPlaceShiftRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wIsCheck = _info.CheckPlaceShift(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wIsCheck = false;
            }

            return _rp;
        }

        public GetOperateTranDtl_PLACERp GetOperateTranDtl_PLACE(GetOperateTranDtl_PLACERt pRt) {
            GetOperateTranDtl_PLACERp _rp = new GetOperateTranDtl_PLACERp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetOperateTranDtl_PLACE(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOperateTranDtl_PLACE_CntRp GetOperateTranDtl_PLACE_Cnt(GetOperateTranDtl_PLACE_CntRt pRt) {
            GetOperateTranDtl_PLACE_CntRp _rp = new GetOperateTranDtl_PLACE_CntRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wRecordCount = _info.GetOperateTranDtl_PLACE_Cnt(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRecordCount = 0;
            }

            return _rp;
        }

        public SetProcessOperatingApprovalRp SetProcessOperatingApproval(SetProcessOperatingApprovalRt pRt) {
            SetProcessOperatingApprovalRp _rp = new SetProcessOperatingApprovalRp();
            int? _errCode = 0;
            string _msg = String.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.SetProcessOperatingApproval(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustWinLossTranByCustomerRp GetCustWinLossTranByCustomer(GetCustWinLossTranByCustomerRt pRt) {
            GetCustWinLossTranByCustomerRp _rp = new GetCustWinLossTranByCustomerRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustWinLossTranByCustomer(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomerCountTelebetTranRp GetCustomerCountTelebetTran(GetCustomerCountTelebetTranRt pRt) {
            GetCustomerCountTelebetTranRp _rp = new GetCustomerCountTelebetTranRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustomerCountTelebetTran(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPlaceNotifyTranLstRp GetPlaceNotifyTranLst(GetPlaceNotifyTranLstRt pRt) {
            GetPlaceNotifyTranLstRp _rp = new GetPlaceNotifyTranLstRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetPlaceNotifyTranLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPlaceNotifyTranMDLstRp GetPlaceNotifyTranMDLst(GetPlaceNotifyTranLstRt pRt) {
            GetPlaceNotifyTranMDLstRp _rp = new GetPlaceNotifyTranMDLstRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetPlaceNotifyTranMDLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetPlaceNotifyTranRp SetPlaceNotifyTran(SetPlaceNotifyTranRt pRt) {
            SetPlaceNotifyTranRp _rp = new SetPlaceNotifyTranRp();
            int? _errCode = 0;
            string _msg = String.Empty;
            long rpRowID = 0;
            try {
                PlaceInfo _info = new PlaceInfo();
                rpRowID = _info.SetPlaceNotifyTran(pRt, ref _errCode, ref _msg);

                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustWinLossStaffRp GetCustWinLossStaff(GetCustWinLossStaffRt pRt) {
            GetCustWinLossStaffRp _rp = new GetCustWinLossStaffRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustWinLossStaff(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCustWinLossStaffRp SetCustWinLossStaff(SetCustWinLossStaffRt pRt) {
            SetCustWinLossStaffRp _rp = new SetCustWinLossStaffRp();
            int? _errCode = 0;
            string _msg = String.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.SetCustWinLossStaff(pRt, ref _errCode, ref _msg);

                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetShiftUser_PlaceFollowRp GetShiftUser_PlaceFollow(GetShiftUser_PlaceFollowRt pRt) {
            GetShiftUser_PlaceFollowRp _rp = new GetShiftUser_PlaceFollowRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetShiftUser_PlaceFollow(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAllShiftUser_PlaceRp GetAllShiftUser_Place(GetAllShiftUser_PlaceRt pRt) {
            GetAllShiftUser_PlaceRp _rp = new GetAllShiftUser_PlaceRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetAllShiftUser_Place(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCompWinLossTranRp GetCompWinLossTran(GetCompWinLossTranRt pRt) {
            GetCompWinLossTranRp _rp = new GetCompWinLossTranRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCompWinLossTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCompWinLossTranDtl_ByCompWLTranRIDRp GetCompWinLossTranDtl_ByCompWLTranRID(GetCompWinLossTranDtl_ByCompWLTranRIDRt pRt) {
            GetCompWinLossTranDtl_ByCompWLTranRIDRp _rp = new GetCompWinLossTranDtl_ByCompWLTranRIDRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCompWinLossTranDtl_ByCompWLTranRID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetCompWinLossTranDtl(SetCompWinLossTranDtlRt pRt) {
            //SetFloorPlanRp _rp = new SetFloorPlanRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _info.SetCompWinLossTranDtl(pRt, ref _errCode, ref _msg);
                _msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _msg;
        }

        public GetLastPlaceShiftRp GetLastPlaceShift(GetLastPlaceShiftRt pRt) {
            GetLastPlaceShiftRp _rp = new GetLastPlaceShiftRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetLastPlaceShift(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string GetCapitalLeaveAmt(long pCustWinLossRID, List<GetRemark_PLACEResult> pCapitalRemarkChangeList, List<GetRemark_PLACEResult> pLeaveRemarkChangeList, ref decimal pCapitalRemarkAmt, ref decimal pLeaveRemarkAmt, ref decimal pCapitalCashAmt) {
            CalWinLoss _calWinLoss = new CalWinLoss();
            return _calWinLoss.GetCapitalLeaveAmt(pCustWinLossRID, pCapitalRemarkChangeList, pLeaveRemarkChangeList, ref pCapitalRemarkAmt, ref pLeaveRemarkAmt, ref pCapitalCashAmt);
        }

        public string GetWinLossAmt(long pRelateCustWLTranRID, long pCustWinLossRID, string pRollTranNo, ref decimal winLossAmt) {
            CalWinLoss _calWinLoss = new CalWinLoss();
            return _calWinLoss.GetWinLossAmt(pRelateCustWLTranRID, pCustWinLossRID, pRollTranNo, ref winLossAmt);
        }

        public CheckCustWinLossSeatRp CheckCustWinLossSeat(CheckCustWinLossSeatRt pRt) {
            CheckCustWinLossSeatRp _rp = new CheckCustWinLossSeatRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wIsCheck = _info.CheckCustWinLossSeat(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wIsCheck = false;
            }

            return _rp;
        }

        public string UpdateAgentTypeRatio(UpdateAgentTypeRatioRt pRt) {
            //SetFloorPlanRp _rp = new SetFloorPlanRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _info.UpdateAgentTypeRatio(pRt, ref _errCode, ref _msg);
                _msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _msg;
        }

        public SetProcessCustExternalRollRp SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            long? _CustomerRid = 0;
            long? _CustExternalRollRid = 0;
            decimal _cashWithdrawal = 0;
            int _base = 10000;
            SetProcessCustExternalRollRp _rp = new SetProcessCustExternalRollRp();
            List<GetCustWinLossRemarkByRollTranNoResult> _custWinLossRemarkList = new List<GetCustWinLossRemarkByRollTranNoResult>();

            try {
                PlaceInfo _info = new PlaceInfo();
                SetProcessCustExternalRollModel _dm = pRt.wLst.FirstOrDefault();

                //Step 1 Get Customer 取現 Amount
                _custWinLossRemarkList = _info.GetCustWinLossRemarkByRollTranNo(new GetCustWinLossRemarkByRollTranNoRt { pRollTranNo = _dm.wRollTranRid.ToString() }, ref _msg);
                _cashWithdrawal = (_custWinLossRemarkList.Where(w => w.wAction == "K").Select(s => s.wAmt).FirstOrDefault() ?? 0) * _base;

                //Step 2 Call Bookcoins API pass fundout amount
                if ((_dm.wCapitalAmt + _dm.wWinLossAmt - _cashWithdrawal) != 0) {
                    // FundOut Amount != 0
                    _info.CallBookCoinsFundOut(_dm, _cashWithdrawal, ref _ErrCode, ref _msg);
                }

                //Step 3 Update Customer external rolling session status = '4'
                if (_ErrCode == 0 || _msg == "REPEAT_TRADE") {
                    _info.SetProcessCustExternalRoll(pRt, ref _ErrCode, ref _msg, ref _CustomerRid, ref _CustExternalRollRid);
                }

                //Step 4 Settle Customer external rolling + Update Customer external rolling session status = '5'
                if (_ErrCode == 0) {
                    _info.SetCustExternalRollSettle(new SetCustExternalRollSettleRt {
                        bMainCompNo = pRt.bMainCompNo,
                        pCustExternalRollRid = _dm.wCustExternalRollRid,
                        pCustWinLossAmt = _dm.wWinLossAmt,
                        pUpdby = _dm.wUpdBy
                    }, ref _ErrCode, ref _msg);
                }

                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetSysTable(SetSysTableRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                PlaceInfo _info = new PlaceInfo();
                _rtn.ReturnRowID = _info.SetSysTable(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }

            return _rtn;
        }

        public GetCustWinLossRelatedRp GetCustWinLossRelated(long pRowID) {
            GetCustWinLossRelatedRp _rp = new GetCustWinLossRelatedRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustWinLossRelated(pRowID, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSMSCustWinLossRemarkRp GetSMSCustWinLossRemark(long pCustWinLossTranRID) {
            GetSMSCustWinLossRemarkRp _rp = new GetSMSCustWinLossRemarkRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetSMSCustWinLossRemark(pCustWinLossTranRID, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetCompWinLossTranRatio(SetCompWinLossTranRatioRt pRt) {
            int? _errCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rtn = _info.SetCompWinLossTranRatio(pRt, ref _errCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public GetCompWinLossTranRatioRp GetCompWinLossTranRatio(GetCompWinLossTranRatioRt pRt) {
            GetCompWinLossTranRatioRp _rp = new GetCompWinLossTranRatioRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCompWinLossTranRatio(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMDContactNotesLstRp GetMDContactNotesLst(GetMDContactNotesLstRt pRt) {
            GetMDContactNotesLstRp _rp = new GetMDContactNotesLstRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetMDContactNotesLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMDContactNotesDtlLstRp GetMDContactNotesDtlLst(GetMDContactNotesDtlLstRt pRt) {
            GetMDContactNotesDtlLstRp _rp = new GetMDContactNotesDtlLstRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetMDContactNotesDtlLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetMDContactNotes(SetMDContactNotesRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                PlaceInfo _info = new PlaceInfo();
                _rtn.ReturnRowID = _info.SetMDContactNotes(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }

            return _rtn;
        }

        public SetQuickTranRequestRp SetQuickTranRequest(SetQuickTranRequestRt pRt) {
            SetQuickTranRequestRp _rp = new SetQuickTranRequestRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.ReturnRowID = _info.SetQuickTranRequest(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetQuickTranRequestWithLoginUsrRp SetQuickTranRequestWithLoginUsr(SetQuickTranRequestWithLoginUsrRt pRt) {
            SetQuickTranRequestWithLoginUsrRp _rp = new SetQuickTranRequestWithLoginUsrRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.ReturnRowID = _info.SetQuickTranRequestWithLoginUsr(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetCustWinLossTableStaffLstRp GetCustWinLossTableStaffLst(GetCustWinLossTableStaffLstRt pRt) {
            GetCustWinLossTableStaffLstRp _rp = new GetCustWinLossTableStaffLstRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustWinLossTableStaffLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustWinLossTranByCompV2Rp GetCustWinLossTranByCompV2(GetCustWinLossTranByCompV2Rt pRt) {
            GetCustWinLossTranByCompV2Rp _rp = new GetCustWinLossTranByCompV2Rp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustWinLossTranByCompV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranInForPlaceByCageV2Rp GetRollTranInForPlaceByCageV2(GetRollTranInForPlaceByCageV2Rt pRt) {
            GetRollTranInForPlaceByCageV2Rp _rp = new GetRollTranInForPlaceByCageV2Rp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetRollTranInForPlaceByCageV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCustWinLossTableStaffRp SetCustWinLossTableStaff(SetCustWinLossTableStaffRt pRt) {
            SetCustWinLossTableStaffRp _rp = new SetCustWinLossTableStaffRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.ReturnRowID = _info.SetCustWinLossTableStaff(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetCustomerMemberClub_CompanyRp GetCustomerMemberClub_Company(GetCustomerMemberClub_CompanyRt pRt) {
            GetCustomerMemberClub_CompanyRp _rp = new GetCustomerMemberClub_CompanyRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustomerMemberClub_Company(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp UpdateCustWinLossRemark_CopyAll(UpdateCustWinLossRemark_CopyAllRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                PlaceInfo _info = new PlaceInfo();
                _rtn.ReturnRowID = _info.UpdateCustWinLossRemark_CopyAll(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }

            return _rtn;
        }

        public ResponseModels.SetBaseRp SetProcessMDContactNotes(SetProcessMDContactNotesRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                PlaceInfo _info = new PlaceInfo();
                _rtn.ReturnRowID = _info.SetProcessMDContactNotes(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }

            return _rtn;
        }

        public GetAgentTripDtlByTranRp GetAgentTripDtlByTran(GetAgentTripDtlByTranRt pRt) {
            GetAgentTripDtlByTranRp _rp = new GetAgentTripDtlByTranRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetAgentTripDtlByTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetRollTranPlaceAgentPhotoRp GetRollTranPlaceAgentPhoto(GetRollTranInForPlaceByCageV2Rt pRt) {
            GetRollTranPlaceAgentPhotoRp _rp = new GetRollTranPlaceAgentPhotoRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetRollTranPlaceAgentPhoto(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranDtlByTranV2Rp GetRollTranDtlByTranV2(GetRollTranDtlByTranV2Rt pRt) {
            GetRollTranDtlByTranV2Rp _rp = new GetRollTranDtlByTranV2Rp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetRollTranDtlByTranV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentTripListByRollInTimeRp GetAgentTripListByRollInTime(GetAgentTripListByRollInTimeRt pRt) {
            GetAgentTripListByRollInTimeRp _rp = new GetAgentTripListByRollInTimeRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetAgentTripListByRollInTime(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp SetProcessTrip(SetProcessTripRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                PlaceInfo _info = new PlaceInfo();
                _rtn.ReturnRowID = _info.SetProcessTrip(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }

            return _rtn;
        }

        public ResponseModels.SetBaseRp SetProcessWinLoss_MDTravelMeetUp(SetProcessWinLoss_MDTravelMeetUpRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                PlaceInfo _info = new PlaceInfo();
                _rtn.ReturnRowID = _info.SetProcessWinLoss_MDTravelMeetUp(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }

            return _rtn;
        }

        public GetMDContactNotesByRollTranNoRp GetMDContactNotesByRollTranNo(GetMDContactNotesByRollTranNoRt pRt) {
            GetMDContactNotesByRollTranNoRp _rp = new GetMDContactNotesByRollTranNoRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetMDContactNotesByRollTranNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }


        public GetMDContactNotesByRefRIDRp GetMDContactNotesByRefRID(GetMDContactNotesByRefRIDRt pRt) {
            GetMDContactNotesByRefRIDRp _rp = new GetMDContactNotesByRefRIDRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetMDContactNotesByRefRID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetMDBossPhoto_ByAgentCodeInRp GetMDBossPhoto_ByAgentCodeIn(GetMDBossPhoto_ByAgentCodeInRt pRt) {
            GetMDBossPhoto_ByAgentCodeInRp _rp = new GetMDBossPhoto_ByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetMDBossPhoto_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        public GetCustWinLossTranLogRp GetCustWinLossTranLog(GetCustWinLossTranLogRt pRt) {
            GetCustWinLossTranLogRp _rp = new GetCustWinLossTranLogRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetCustWinLossTranLog(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetAgentTypeRatioRp GetAgentTypeRatio(GetAgentTypeRatioRt pRt) {
            GetAgentTypeRatioRp _rp = new GetAgentTypeRatioRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetAgentTypeRatio(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetAgent_ByKeyRp GetAgent_ByKey(GetAgentByKeyRt pRt) {
            GetAgent_ByKeyRp _rp = new GetAgent_ByKeyRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wResult = _info.GetAgent_ByKey(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public SetAgentRp SetAgent(SetAgentRt pRt) {
            SetAgentRp _rp = new SetAgentRp();
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wResult = _info.SetAgent(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.wResult = null;
                if (_ex.Message == _msg) {
                    _rp.msg = _msg;
                } else {
                    _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                }
            }

            return _rp;
        }



        public GetFollowTeamMember_ByAgentCodeInRp GetFollowTeamMember_ByAgentCodeIn(GetFollowTeamMember_ByAgentCodeInRt pRt) {
            GetFollowTeamMember_ByAgentCodeInRp _rp = new GetFollowTeamMember_ByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetFollowTeamMember_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        public GetCustWinLossTran_MDAgentTypeRp GetCustWinLossTran_MDAgentType(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCustWinLossTran_MDAgentTypeRp _rp = new GetCustWinLossTran_MDAgentTypeRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wData = _info.GetCustWinLossTran_MDAgentType(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentAuthByCodeInRp GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt) {
            GetAgentAuthByCodeInRp _rp = new GetAgentAuthByCodeInRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetAgentAuthByCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetDocumentByGuidRp GetDocumentByGuid(GetDocumentByGuidRt pRt) {
            GetDocumentByGuidRp _rp = new GetDocumentByGuidRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetDocumentByGuid(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetAgentFollowMD_ByAgentCodeInRp GetAgentFollowMD_ByAgentCodeIn(GetAgentFollowMD_ByAgentCodeInRt pRt) {
            GetAgentFollowMD_ByAgentCodeInRp _rp = new GetAgentFollowMD_ByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetAgentFollowMD_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }




        public void Add_ErrorLog(Add_ErrorLogRt pRt) {

            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _info.Add_ErrorLog(pRt, ref _msg);
            } catch (Exception _ex) {

            }

        }

        public GetSMSCustWinLossTripRp GetSMSCustWinLossTrip(GetSMSCustWinLossTripRt pRt) {
            GetSMSCustWinLossTripRp _rp = new GetSMSCustWinLossTripRp();
            string _msg = String.Empty;
            long? _TripRid = 0;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetSMSCustWinLossTrip(pRt, ref _TripRid, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.wTripRid = _TripRid;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOpenTranRequestLstRp GetOpenTranRequestLst(GetOpenTranRequestLstRt pRt) {
            GetOpenTranRequestLstRp _rp = new GetOpenTranRequestLstRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetOpenTranRequestLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetOpenTranRequestDtlLstRp GetOpenTranRequestDtlLst(GetOpenTranRequestDtlLstRt pRt) {
            GetOpenTranRequestDtlLstRp _rp = new GetOpenTranRequestDtlLstRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetOpenTranRequestDtlLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetOpenTranRequestRp GetOpenTranRequest(GetOpenTranRequestRt pRt) {
            GetOpenTranRequestRp _rp = new GetOpenTranRequestRp();
            string _msg = string.Empty;
            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetOpenTranRequest(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetOpenTranRequestRp SetOpenTranRequest(SetOpenTranRequestRt pRt) {
            SetOpenTranRequestRp _rp = new SetOpenTranRequestRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.SetOpenTranRequest(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMDContactNotesAgentTypeRatioRp GetMDContactNotesAgentTypeRatio(GetMDContactNotesAgentTypeRatioRt pRt) {
            GetMDContactNotesAgentTypeRatioRp _rp = new GetMDContactNotesAgentTypeRatioRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wLst = _info.GetMDContactNotesAgentTypeRatio(pRt);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPitGamingInfoTotalAmtRp GetPitGamingInfoTotalAmt(GetPitGamingInfoTotalAmtRt pRt) {
            GetPitGamingInfoTotalAmtRp _rp = new GetPitGamingInfoTotalAmtRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wResult = _info.GetPitGamingInfoTotalAmt(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public CallCreateLiveGameAdmissionRp CallCreateLiveGameAdmission(CallCreateLiveGameAdmissionRt pRt) {
            CallCreateLiveGameAdmissionRp _rp = new CallCreateLiveGameAdmissionRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wAdmissionID = _info.CallCreateLiveGameAdmission(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetTelebetCompSetRp GetTelebetCompSet(GetTelebetCompSetRt pRt) {
            GetTelebetCompSetRp _rp = new GetTelebetCompSetRp();
            string _msg = String.Empty;

            try {
                PlaceInfo _info = new PlaceInfo();
                _rp.wResult = _info.GetTelebetCompSet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

    }
}
