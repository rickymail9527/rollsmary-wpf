using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Settlement.Service {
    public class SettlementRepository : ISettlementRepository {

        private SettlementServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            SettlementServiceClient _client = new SettlementServiceClient(_certBaseBinding, ConnectionSet.SettlementEndpointAddress);
            Share.Utils.ConfigureCustomBinding<ISettlementService>(_client);
            return _client;
        }

        public async Task<GetChipRp> GetChip(GetChipRt pRt) {
            GetChipRp _rtnList = new GetChipRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetChipAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetGroupMarkerSettleRp> GetGroupMarkerSettle(GetGroupMarkerSettleRt pRt) {
            GetGroupMarkerSettleRp _rtnList = new GetGroupMarkerSettleRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetGroupMarkerSettleAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetGroupMarkerSettleDtlRp> GetGroupMarkerSettleDtl(GetGroupMarkerSettleRt pRt) {
            GetGroupMarkerSettleDtlRp _rtnList = new GetGroupMarkerSettleDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetGroupMarkerSettleDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetRollTypeRp> GetRollType(GetRollTypeRt pRt) {
            GetRollTypeRp _rtnList = new GetRollTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetRollTypeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<SetProcessSettleItemDrinkSetRp> SetProcessSettleItemDrinkSet(SetProcessSettleItemDrinkSetRt pRt) {
            SetProcessSettleItemDrinkSetRp _rtnList = new SetProcessSettleItemDrinkSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetProcessSettleItemDrinkSetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetSettleItemSetRp> GetSettleItemSet(GetSettleItemSetRt pRt) {
            GetSettleItemSetRp _rtnList = new GetSettleItemSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetSettleItemSetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<SetSettleItemSetRp> SetSettleItemSet(SetSettleItemSetRt pRt) {
            SetSettleItemSetRp _rtnList = new SetSettleItemSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetSettleItemSetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetSpecificCommissionApplicationAgentAndAgentFollowDetailRp> GetSpecificCommissionApplicationAgentAndAgentFollowDetail(GetSpecificCommissionApplicationAgentAndAgentFollowDetailRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.GetSpecificCommissionApplicationAgentAndAgentFollowDetailAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
        }

        public async Task<GetAgentByCodeRp> GetAgentByCode(GetAgentByCodeRt pRt) {
            GetAgentByCodeRp _rtnList = new GetAgentByCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetAgentByCodeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetAgentByCodeWithStatusRp> GetAgentByCodeWithStatus(GetAgentByCodeWithStatusRt pRt) {
            GetAgentByCodeWithStatusRp _rtnList = new GetAgentByCodeWithStatusRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetAgentByCodeWithStatusAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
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

        public async Task<GetActiveRptRp> GetActiveReport(string pToken) {
            GetActiveRptRp _rtn = new GetActiveRptRp();
            try {
                using (var _client = CreateClient()) {
                    GetExcelExportRt _rt = new GetExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rtn = await _client.ActiveRptAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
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

        //public async Task<GetIOUPenaltyRp> GetIOUPenalty(GetIOUPenaltyRt pRt) {
        //    GetIOUPenaltyRp _rtnList = new GetIOUPenaltyRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtnList = await _client.GetIOUPenaltyAsync(pRt);
        //        }
        //        catch (Exception _ex) {
        //            throw _ex;
        //        }
        //    }
        //    return _rtnList;
        //}

        public async Task<GetIOUPenaltyListRp> GetIOUPenaltyList(GetIOUPenaltyListRt pRt) {
            GetIOUPenaltyListRp _rtnList = new GetIOUPenaltyListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetIOUPenaltyListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetIOUPenaltyRtnListRp> GetIOUPenaltyRtnList(GetIOUPenaltyRtnListRt pRt) {
            GetIOUPenaltyRtnListRp _rtnList = new GetIOUPenaltyRtnListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetIOUPenaltyRtnListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetIOUPenalty_ByRowIDRp> GetIOUPenalty_ByRowID(long rowid) {
            GetIOUPenalty_ByRowIDRp _rtnList = new GetIOUPenalty_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetIOUPenalty_ByRowIDAsync(new GetByRowIdRt() {
                        RowID = rowid,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bUsrId = LoginInfo.wUserId
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetIOUPenaltyRtnRp> GetIOUPenaltyRtn(long pPenaltyRID) {
            GetIOUPenaltyRtnRp _rtnList = new GetIOUPenaltyRtnRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetIOUPenaltyRtnAsync(new GetIOUPenaltyRtnRt() {
                        pPenaltyRID = pPenaltyRID,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bUsrId = LoginInfo.wUserId
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetIOUPenaltyDailyDtlRp> GetIOUPenaltyDailyDtl(string pAgentCodeIn, string pRefNo, string pYearMth, long? pPenaltyRID, string pMType) {
            GetIOUPenaltyDailyDtlRp _rtnList = new GetIOUPenaltyDailyDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetIOUPenaltyDailyDtlAsync(new GetIOUPenaltyDailyDtlRt() {
                        pAgentCodeIn = pAgentCodeIn,
                        pRefNo = pRefNo,
                        pYearMth = pYearMth,
                        pPenaltyRID = pPenaltyRID,
                        pMType = pMType,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bUsrId = LoginInfo.wUserId
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetIOUTran_ByRefNoRp> GetIOUTran_ByRefNo(string pRefNo) {
            GetIOUTran_ByRefNoRp _rtnList = new GetIOUTran_ByRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetIOUTran_ByRefNoAsync(new GetIOUTran_ByRefNoRt() {
                        pRefNo = pRefNo,
                        pLineGrp = LoginInfo.wLineGrp,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bUsrId = LoginInfo.wUserId
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetSpecialIOUTran_ByRefNoTypeRp> GetSpecialIOUTran_ByRefNoType(string pRefNo, string pType) {
            GetSpecialIOUTran_ByRefNoTypeRp _rtnList = new GetSpecialIOUTran_ByRefNoTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetSpecialIOUTran_ByRefNoTypeAsync(new GetSpecialIOUTran_ByRefNoTypeRt() {
                        pRefNo = pRefNo,
                        pType = pType,
                        pLineGrp = LoginInfo.wLineGrp,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bUsrId = LoginInfo.wUserId
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<SetProcessIOUPenaltyRp> SetProcessIOUPenalty(GetIOUPenalty_ByRowIDResult pData, List<GetIOUPenaltyDailyDtlResult> pDataDtl, ActionType pActionType) {
            SetProcessIOUPenaltyRp _rtnList = new SetProcessIOUPenaltyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetProcessIOUPenaltyAsync(new SetProcessIOUPenaltyRt() {
                        pData = new GetIOUPenalty_ByRowIDResult[] { pData },
                        pDataDtl = pDataDtl.ToArray(),
                        bActionType = pActionType == ActionType.INSERT ? 'I' : (pActionType == ActionType.DELETE ? 'D' : 'U'),
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bUsrId = LoginInfo.wUserId
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }
        public async Task<decimal?> GetIOUPenaltyOutstanding(int pCompNo, string pAgentCodeIn, string pCurrCode) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.GetIOUPenaltyOutstandingAsync(new GetIOUPenaltyOutstandingRt() {
                        pCompNo = pCompNo,
                        //pCageCodeIn = pCageCodeIn,
                        pAgentCodeIn = pAgentCodeIn,
                        pCurrCode = pCurrCode,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bUsrId = LoginInfo.wUserId
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
        }

        public async Task<GetSettleItemDrinkSetLstRp> GetSettleItemDrinkSetLstAsync(GetSettleItemDrinkSetLstRt pRt) {
            GetSettleItemDrinkSetLstRp _rtnList = new GetSettleItemDrinkSetLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetSettleItemDrinkSetLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public GetSettleItemDrinkSetLstRp GetSettleItemDrinkSetLst(GetSettleItemDrinkSetLstRt pRt) {
            GetSettleItemDrinkSetLstRp _rtnList = new GetSettleItemDrinkSetLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = _client.GetSettleItemDrinkSetLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetSettleItemDrinkSetRp> GetSettleItemDrinkSet(GetSettleItemDrinkSetRt pRt) {
            GetSettleItemDrinkSetRp _rtnList = new GetSettleItemDrinkSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetSettleItemDrinkSetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<string> SetSettleItemDrinkSet(SetSettleItemDrinkSetRt pRt) {
            string _rtnList = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetSettleItemDrinkSetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetSettleItemSetOtherRp> GetSettleItemSetOther(GetSettleItemSetOtherRt pRt) {
            GetSettleItemSetOtherRp _rtn = new GetSettleItemSetOtherRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetSettleItemSetOtherAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleItemSetOther_ByRowIDRp> GetSettleItemSetOther_ByRowID(long RowID) {
            GetSettleItemSetOther_ByRowIDRp _rtn = new GetSettleItemSetOther_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleItemSetOther_ByRowIDAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<string> SetSettleItemSetOther(List<GetSettleItemSetOther_ByRowIDResult> pData, char pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSettleItemSetOtherAsync(
                        new SetSettleItemSetOtherRt() {
                            pData = pData.ToArray(),
                            bActionType = pActionType,
                            bCageCodeIn = LoginInfo.wCageCodeIn,
                            bMainCompNo = LoginInfo.wCompMainNo
                        });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUPenaltySetListRp> GetIOUPenaltySetList(GetIOUPenaltySetListRt pRt) {
            GetIOUPenaltySetListRp _rtnList = new GetIOUPenaltySetListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetIOUPenaltySetListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }
        public async Task<GetBFTranRp> GetBFTran(GetBFTranRt pRt) {
            GetBFTranRp _rtn = new GetBFTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetBFTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetAdditionalFeeExpTranRp> SetAdditionalFeeExpTran(SetAdditionalFeeExpTranRt pRt) {
            SetAdditionalFeeExpTranRp _rtnList = new SetAdditionalFeeExpTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetAdditionalFeeExpTranAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetBFTran_ByRowIDRp> GetBFTran_ByRowId(long RowID) {
            GetBFTran_ByRowIDRp _rtn = new GetBFTran_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBFTran_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetBFTranRtn_ByBFRIDRp> GetBFTranRtn_ByBFRID(long RowID) {
            GetBFTranRtn_ByBFRIDRp _rtn = new GetBFTranRtn_ByBFRIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBFTranRtn_ByBFRIDAsync(new GetByRowIdRt() { RowID = RowID, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBFTranOutStandingRp> GetBFTranOutStanding(int pCompNo, string pCageCodeIn, string pYearMth, string pAgentCodeIn, string pItemGrp, string pCurrCode, string pPointType) {
            GetBFTranOutStandingRp _rtn = new GetBFTranOutStandingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBFTranOutStandingAsync(
                        new GetBFTranOutStandingRt() {
                            pCompNo = pCompNo,
                            pCageCodeIn = pCageCodeIn,
                            pYearMth = pYearMth,
                            pAgentCodeIn = pAgentCodeIn,
                            pItemGrp = pItemGrp,
                            pCurrCode = pCurrCode,
                            pPointType = pPointType
                        });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetBFTran(List<GetBFTran_ByRowIDResult> pSetBFTranData, char pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetBFTranAsync(new SetBFTranRt() { pBFTranData = pSetBFTranData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetIOUPenalyteSet(SetIOUPenalyteSetRt pRt) {
            string _rtnList = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetIOUPenalyteSetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<string> UpdIOU_CreditDay_Rate(UpdIOU_CreditDay_RateRt pRt) {
            string _rtnList = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.UpdIOU_CreditDay_RateAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetRollingAgentForMonthlyAdjustRp> GetRollingAgentForMonthlyAdjust(GetRollingAgentForMonthlyAdjustRt pRt) {
            GetRollingAgentForMonthlyAdjustRp _rtn = new GetRollingAgentForMonthlyAdjustRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRollingAgentForMonthlyAdjustAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetProcessRollingAgentForMonthlyAdjust(List<GetRollingAgentForMonthlyAdjustResult> pData, char pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessRollingAgentForMonthlyAdjustAsync(
                        new SetProcessRollingAgentForMonthlyAdjustRt() {
                            pData = pData.ToArray(),
                            bActionType = pActionType,
                            bCageCodeIn = LoginInfo.wCageCodeIn,
                            bMainCompNo = LoginInfo.wCompMainNo
                        });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SettleInstantSetRp> GetSettleInstantSet(string pSettleType, string pItemCode) {
            SettleInstantSetRp _rtn = new SettleInstantSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantSetAsync(new GetSettleInstantSetRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pSettleType = pSettleType,
                        pItemCode = pItemCode
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetSettleInstantPointExpenseRp> GetSettleInstantPointExpense(GetSettleInstantPointExpenseRt pRt) {
            var _rtn = new GetSettleInstantPointExpenseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantPointExpenseAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleInstantPointExpense_ByTranNoRp> GetSettleInstantPointExpense_ByTranNo(GetSettleInstantPointExpense_ByTranNoRt pRt) {
            var _rtn = new GetSettleInstantPointExpense_ByTranNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantPointExpense_ByTranNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SettleInstantSetRp> SetSettleInstantSet(List<GetSettleInstantSetResult> pData) {
            SettleInstantSetRp _rtn = new SettleInstantSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSettleInstantSetAsync(new SetSettleInstantSetRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pData = pData.ToArray()
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompRateByLineGrpRp> GetCompRateByLineGrp(GetCompRateByLineGrpRt pRt) {
            GetCompRateByLineGrpRp _rtn = new GetCompRateByLineGrpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompRateByLineGrpAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleTranRp> GetSettleTran(GetSettleTranRt pRt) {
            GetSettleTranRp _rtn = new GetSettleTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCommissionSummaryRp> GetCommissionSummary(GetCommissionSummaryRt pRt) {
            GetCommissionSummaryRp _rtn = new GetCommissionSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCommissionSummaryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleTranDtlSumRp> GetSettleTranDtlSum(GetSettleTranDtlSumRt pRt) {
            GetSettleTranDtlSumRp _rtn = new GetSettleTranDtlSumRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleTranDtlSumAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleLocationPeriodRp> GetSettleLocationPeriod(string pUserLineGrp, string pLocationGrp) {
            GetSettleLocationPeriodRp _rtn = new GetSettleLocationPeriodRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleLocationPeriodAsync(new GetSettleLocationPeriodRt() {
                        pUserLineGrp = pUserLineGrp,
                        pLocationGrp = pLocationGrp
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCommissionCardRp> GetCommissionCard(string pYearMth) {
            GetCommissionCardRp _rtn = new GetCommissionCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCommissionCardAsync(new GetCommissionCardRt() {
                        pYearMth = pYearMth
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummary_IOUStatusRp> GetAgentSummary_IOUStatus(string pAgentCodeIn, string pShow2ndShareIOU) {
            GetAgentSummary_IOUStatusRp _rtn = new GetAgentSummary_IOUStatusRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentSummary_IOUStatusAsync(new GetAgentSummary_IOUStatusRt() {
                        pAgentCodeIn = pAgentCodeIn,
                        pShow2ndShareIOU = pShow2ndShareIOU
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> UpdateMSYSValueByRowID(string pLocationGrp, long pRowId, string pValue) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.UpdateMSYSValueByRowIDAsync(new UpdateMSYSValueByRowIDRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pYearMth = pValue,
                        pUserLineGrp = LoginInfo.wLineGrp,
                        pLocationGrp = pLocationGrp,
                        pRowId = pRowId,
                        pValue = pValue
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public async Task<SetBaseRp> UpdateCustomerForSettleTranInstant(List<SetSettleInstantResult> pData) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.UpdateCustomerForSettleTranInstantAsync(new SetSettleInstantInfoRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pData = pData.ToArray()
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public async Task<string> SetGroupMarkerSettle(SetGroupMarkerSettleRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetGroupMarkerSettleAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetGenGroupMarkerSettle(SetGenGroupMarkerSettleRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetGenGroupMarkerSettleAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetProcessSettleTran(GetSettleTranResult pData) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.SetProcessSettleTranAsync(new SetSettleTranRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bActionType = 'U',
                        pData = new GetSettleTranResult[] { pData }
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public async Task<string> SetSettleTran(List<GetSettleTranResult> pData, char pActionType) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.SetSettleTranAsync(new SetSettleTranRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bActionType = pActionType,
                        pData = pData.ToArray()
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public async Task<int?> GetMthEndPeriod(string pLineGrp) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.GetMthEndPeriodAsync(new GetMthEndPeriodRt() {
                        pLineGrp = pLineGrp
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public async Task<string> WriteUserEnquiryLog(WriteUserEnquiryLogRt pRt) {
            string _rtn = string.Empty; ;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.WriteUserEnquiryLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettlementCurrListRp> GetSettlementCurrList(GetSettlementCurrListRt pRt) {
            GetSettlementCurrListRp _rtn = new GetSettlementCurrListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettlementCurrListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettlementCurrLstRp> GetSettlementCurrLst(GetSettlementCurrLstRt pRt) {
            GetSettlementCurrLstRp _rtn = new GetSettlementCurrLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettlementCurrLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<bool> CheckSettleItemFinish(CheckSettleItemFinishRt pRt) {
            bool _rtn = false;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CheckSettleItemFinishAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetMthEndServiceLogRp> GetMthEndServiceLog(GetMthEndServiceLogRt pRt) {
            GetMthEndServiceLogRp _rtn = new GetMthEndServiceLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMthEndServiceLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMthEndInfoRp> GetMthEndInfo(GetMthEndInfoRt pRt) {
            GetMthEndInfoRp _rtn = new GetMthEndInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMthEndInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string[]> GetMthEndRecCount(GetMthEndRecCountRt pRt) {
            string[] _rtnList = { string.Empty, string.Empty, string.Empty };
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetMthEndRecCountAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<string> spzDelMthEndInfo(spzDelMthEndInfoRt pRt) {
            string _rtnList = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.spzDelMthEndInfoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetSettleInstantInfoRp> GetSettleInstantInfo(GetSettleInstantInfoRt pRt) {
            GetSettleInstantInfoRp _rtnList = new GetSettleInstantInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetSettleInstantInfoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<spqGetSettleInstantInfoRp> spqGetSettleInstantInfo(spqGetSettleInstantInfoRt pRt) {
            var _rtnList = new spqGetSettleInstantInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.spqGetSettleInstantInfoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }
        public async Task<SetSettleInstantRp> SetSettleInstant(SetSettleInstantRt pRt) {
            var _rtnList = new SetSettleInstantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetSettleInstantAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }
        public async Task<SetSettleInstantV2Rp> SetSettleInstantV2(SetSettleInstantV2Rt pRt) {
            var _rtnList = new SetSettleInstantV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetSettleInstantV2Async(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }
        public async Task<GetCustomerForSTRp> GetCustomerForST(GetCustomerForSTRt pRt) {
            GetCustomerForSTRp _rtnList = new GetCustomerForSTRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetCustomerForSTAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetSettleTranInstantBySettleTranNoRp> GetSettleTranInstantBySettleTranNo(GetSettleTranInstantBySettleTranNoRt pRt) {
            GetSettleTranInstantBySettleTranNoRp _rtnList = new GetSettleTranInstantBySettleTranNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetSettleTranInstantBySettleTranNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetSettleTranInstantRp> GetSettleTranInstant(GetSettleTranInstantRt pRt) {
            GetSettleTranInstantRp _rtnList = new GetSettleTranInstantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetSettleTranInstantAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<SetUpdateCustomerForSettleTranInstantRp> SetUpdateCustomerForSettleTranInstant(SetUpdateCustomerForSettleTranInstantRt pRt) {
            var _rtn = new SetUpdateCustomerForSettleTranInstantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUpdateCustomerForSettleTranInstantAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetUpdateInstantConfirmPrintOutRp> SetUpdateInstantConfirmPrintOut(SetUpdateInstantConfirmPrintOutRt pRt) {
            var _rtn = new SetUpdateInstantConfirmPrintOutRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUpdateInstantConfirmPrintOutAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleInstantPrintOutRp> GetSettleInstantPrintOut(GetSettleInstantPrintOutRt pRt) {
            var _rtn = new GetSettleInstantPrintOutRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantPrintOutAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<GetSettleInstantRollingRp> GetSettleInstantRolling(GetSettleInstantRollingRt pRt) {
            var _rtn = new GetSettleInstantRollingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantRollingAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<GetSettleInstantRollingV2Rp> GetSettleInstantRollingV2(GetSettleInstantRollingV2Rt pRt) {
            var _rtn = new GetSettleInstantRollingV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantRollingV2Async(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public GetSettleInstantRollingDtlRp GetSettleInstantRollingDtl(GetSettleInstantRollingDtlRt pRt) {
            var _rtn = new GetSettleInstantRollingDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSettleInstantRollingDtl(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<GetShiftAuthHasRightRp> GetShiftAuthHasRight(GetShiftAuthHasRighRt pRt) {
            var _rtn = new GetShiftAuthHasRightRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShiftAuthHasRightAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCommByDrinkGrpRp> GetAgentCommByDrinkGrp(GetAgentCommByDrinkGrpRt pRt) {
            var _rtn = new GetAgentCommByDrinkGrpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCommByDrinkGrpAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerByAgentCodeInRp> GetCustomerByAgentCodeIn(GetCustomerByAgentCodeInRt pRt) {
            var _rtn = new GetCustomerByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerByAgentCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSMSSentSuccessfulRp> GetSMSSentSuccessful(GetSMSSentSuccessfulRt pRt) {
            var _rtn = new GetSMSSentSuccessfulRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSMSSentSuccessfulAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleInstantSetManilaRp> GetSettleInstantSetManila(GetSettleInstantSetManilaRt pRt) {
            var _rtn = new GetSettleInstantSetManilaRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantSetManilaAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettlePeriodListRp> GetSettlePeriodList(GetSettlePeriodListRt pRt) {
            var _rtn = new GetSettlePeriodListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettlePeriodListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCalcChipTranInterestRp> GetCalcChipTranInterest(GetCalcChipTranInterestRt pRt) {
            var _rtn = new GetCalcChipTranInterestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCalcChipTranInterestAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipIntTmpBatchNoRp> GetChipIntTmpBatchNo(GetChipIntTmpBatchNoRt pRt) {
            var _rtn = new GetChipIntTmpBatchNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipIntTmpBatchNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<CountRp> GetChipIntTmpCount(string pYear, string pMonth, string pLineGrp) {
            var _rtn = new CountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipIntTmpCountAsync(new GetChipIntTmpCountRt() {
                        pYear = pYear,
                        pMonth = pMonth,
                        pLineGrp = pLineGrp
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<CountRp> GetChipTranForInterestCount(string pYearMth, string pLineGrp, string pLocationGrp) {
            var _rtn = new CountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTranForInterestCountAsync(new GetChipTranForInterestRt() {
                        pYearMth = pYearMth,
                        pLineGrp = pLineGrp,
                        pLocationGrp = pLocationGrp
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<CountRp> GetChipTranForChkDuplicateRunInterestCount(string pYearMth, string pLineGrp, string pLocationGrp, string pBatchNo) {
            var _rtn = new CountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTranForChkDuplicateRunInterestCountAsync(new GetChipTranForChkDuplicateRunInterestRt() {
                        pYearMth = pYearMth,
                        pLineGrp = pLineGrp,
                        pLocationGrp = pLocationGrp,
                        pBatchNo = pBatchNo
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipTranForInterestRp> GetChipTranForInterest(string pYearMth, string pLineGrp, string pLocationGrp) {
            var _rtn = new GetChipTranForInterestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTranForInterestAsync(new GetChipTranForInterestRt() {
                        pYearMth = pYearMth,
                        pLineGrp = pLineGrp,
                        pLocationGrp = pLocationGrp
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetInterestRateRp> GetInterestRate(string pUserLineGrp) {
            var _rtn = new GetInterestRateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetInterestRateAsync(new GetInterestRateRt() {
                        pUserLineGrp = pUserLineGrp
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipTranInterestRp> GetChipTranInterest(string pYearMth, string pUserLineGrp) {
            var _rtn = new GetChipTranInterestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTranInterestAsync(new GetChipTranInterestRt() {
                        pYearMth = pYearMth,
                        pUserLineGrp = pUserLineGrp
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentByCodeInRp> GetAgentByCodeIn(GetAgentByCodeInRt pRt) {
            var _rtn = new GetAgentByCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentByCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBonusPointsRp> GetBonusPoints(GetBonusPointsRt pRt) {
            var _rtn = new GetBonusPointsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBonusPointsAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBonusPoints_ByRowIDRp> GetBonusPoints_ByRowID(long RowID) {
            GetBonusPoints_ByRowIDRp _rtn = new GetBonusPoints_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBonusPoints_ByRowIDAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetBonusPoints(System.Collections.Generic.List<GetBonusPoints_ByRowIDResult> pData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetBonusPointsAsync(new SetBonusPointsRt() { pData = pData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBonusPointsLogRp> GetBonusPointsLog(GetBonusPointsLogRt pRt) {
            var _rtn = new GetBonusPointsLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBonusPointsLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetBonusPointsLog(SetBonusPointsLogRt pRt) {
            var _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetBonusPointsLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<OnlyMsgRp> GenBonusPoints(GenBonusPointsRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GenBonusPointsAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetComplexCommSummaryRp> GetComplexCommSummary(GetComplexCommSummaryRt pRt) {
            GetComplexCommSummaryRp _rtn = new GetComplexCommSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetComplexCommSummaryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GeteSettleTranAdditionalFeeRp> GeteSettleTranAdditionalFee(GeteSettleTranAdditionalFeeRt pRt) {
            GeteSettleTranAdditionalFeeRp _rtn = new GeteSettleTranAdditionalFeeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GeteSettleTranAdditionalFeeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcesseSettleTranAdditionalFeeRp> SetProcesseSettleTranAdditionalFee(SetProcesseSettleTranAdditionalFeeRt pRt) {
            SetProcesseSettleTranAdditionalFeeRp _rtn = new SetProcesseSettleTranAdditionalFeeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcesseSettleTranAdditionalFeeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleTranComplexRp> GetSettleTranComplexLst(GetSettleTranComplexRt pRt) {
            GetSettleTranComplexRp _rtn = new GetSettleTranComplexRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleTranComplexLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleTranMgmDtlRp> GetSettleTranMgmDtlAsync(GetSettleTranMgmDtlRt pRt) {
            GetSettleTranMgmDtlRp _rtn = new GetSettleTranMgmDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleTranMgmDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetInstantCardRp> GetDefaultInstantCardByAgentCodeInAsync(GetInstantCardRt pRt) {
            GetInstantCardRp _rtn = new GetInstantCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDefaultInstantCardByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetSettleTranComplexRp> SetSettleTranPaidAsync(SetSettleTranPaidRt pRt) {
            SetSettleTranComplexRp _rtn = new SetSettleTranComplexRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSettleTranPaidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleTranByGuidRp> GetSettleTranByGuid(GetSettleTranByGuidRt pRt) {
            GetSettleTranByGuidRp _rtn = new GetSettleTranByGuidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleTranByGuidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetPenaltyCentreRp> SetPenaltyCentre(GetIOUPenalty_ByRowIDResult pData, List<GetIOUPenaltyDailyDtlResult> pDataDtl, ActionType pActionType, long pUpdBy, long pAuthBy) {
            SetPenaltyCentreRp _rtnList = new SetPenaltyCentreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetPenaltyCentreAsync(new SetPenaltyCentreRt() {
                        pData = new GetIOUPenalty_ByRowIDResult[] { pData },
                        pDataDtl = pDataDtl.ToArray(),
                        bActionType = pActionType == ActionType.INSERT ? 'I' : (pActionType == ActionType.DELETE ? 'D' : 'U'),
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                        bMainCounter = LoginInfo.wCounterMain,
                        bUsrId = LoginInfo.wUserId,
                        pUpdBy = pUpdBy,
                        pAuthBy = pAuthBy
                    });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetMthEndFxRateRp> GetMthEndFxRate(GetMthEndFxRateRt pRt) {
            GetMthEndFxRateRp _rtn = new GetMthEndFxRateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMthEndFxRateAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetMthEndFxRateRp SetMthEndFxRate(SetMthEndFxRateRt pRt) {
            SetMthEndFxRateRp _rtn = new SetMthEndFxRateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetMthEndFxRate(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetSettleTranAdminModeRp SetSettleTranAdminMode(SetSettleTranAdminModeRt pRt) {
            SetSettleTranAdminModeRp _rtn = new SetSettleTranAdminModeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetSettleTranAdminMode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetOutstandingBFPointListByAgent_SettlementRp> GetOutstandingBFPointListByAgent_Settlement(GetOutstandingBFPointListByAgent_SettlementRt pRt) {
            GetOutstandingBFPointListByAgent_SettlementRp _rtn = new GetOutstandingBFPointListByAgent_SettlementRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetOutstandingBFPointListByAgent_SettlementAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_RemainRp> GetIOUTran_Remain(GetIOUTran_RemainRt pRt) {
            GetIOUTran_RemainRp _rtn = new GetIOUTran_RemainRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUTran_RemainAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBFTranTransfer_ByRowIDRp> GetBFTranTransfer_ByRowID(long RowID) {
            GetBFTranTransfer_ByRowIDRp _rtn = new GetBFTranTransfer_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBFTranTransfer_ByRowIDAsync(new GetByRowIdRt() { RowID = RowID, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetBFTran_ByGuidRp> GetBFTran_ByGuid(string pGuid) {
            GetBFTran_ByGuidRp _rtn = new GetBFTran_ByGuidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBFTran_ByGuidAsync(new GetBFTran_ByGuidRt() { pGuid = pGuid, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<OnlyMsgRp> SetProcessBFTranTransfer(List<GetBFTranTransfer_ByRowIDResult> pSetBFTranData, char pActionType) {
            var _rtn = new OnlyMsgRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessBFTranTransferAsync(new SetProcessBFTranTransferRt() { wLst = pSetBFTranData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBFTranTransferLstRp> GetBFTranTransferLst(GetBFTranTransferLstRt pRt) {
            GetBFTranTransferLstRp _rtnList = new GetBFTranTransferLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetBFTranTransferLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetBFTranLstRp> GetBFTranLst(GetBFTranLstRt pRt) {
            GetBFTranLstRp _rtnList = new GetBFTranLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetBFTranLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }
        public async Task<GetSettleTranExpenseRp> GetSettleTranExpense(GetSettleTranExpenseRt pRt) {
            GetSettleTranExpenseRp _rtnList = new GetSettleTranExpenseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetSettleTranExpenseAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<SetGroupMarkerTradeRp> SetGroupMarkerTrade(SetGroupMarkerTradeRt pRt) {
            SetGroupMarkerTradeRp _rtnList = new SetGroupMarkerTradeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetGroupMarkerTradeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetChip_ByLocationRp> GetChip_ByLocation(GetChip_ByLocationRt pRt) {
            GetChip_ByLocationRp _rtnList = new GetChip_ByLocationRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetChip_ByLocationAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<OnlyMsgRp> SetSettleItemSet_Special(SetSettleItemSet_SpecialRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSettleItemSet_SpecialAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetEasyBetMthEndInfoRp> GetEasyBetMthEndInfo(GetEasyBetMthEndInfoRt pRt) {
            var _rtn = new GetEasyBetMthEndInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEasyBetMthEndInfoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<string> SetEasyBetMthEndSettle(SetEasyBetMthEndSettleRt pRt) {
            string _rtn = "";
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetEasyBetMthEndSettleAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetServiceLogRp> GetServiceLog(GetServiceLogRt pRt) {
            GetServiceLogRp _rtn = new GetServiceLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetServiceLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleInstantCardSetLstRp> GetSettleInstantCardSetLst(GetSettleInstantCardSetLstRt pRt) {
            GetSettleInstantCardSetLstRp _rtn = new GetSettleInstantCardSetLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantCardSetLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<OnlyMsgRp> SetSettleInstantCardSet(SetSettleInstantCardSetRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSettleInstantCardSetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<OnlyMsgRp> SetSettleInstantCardSetProcess(SetSettleInstantCardSetProcessRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSettleInstantCardSetProcessAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSettleInstantCommSetLstRp> GetSettleInstantCommSetLst(GetSettleInstantCommSetLstRt pRt) {
            GetSettleInstantCommSetLstRp _rtn = new GetSettleInstantCommSetLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantCommSetLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<OnlyMsgRp> SetSettleInstantCommSet(SetSettleInstantCommSetRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSettleInstantCommSetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<OnlyMsgRp> SetSettleInstantCommSetProcess(SetSettleInstantCommSetProcessRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSettleInstantCommSetProcessAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSettleInstantCardSetLst_ByAgentRp> GetSettleInstantCardSetLst_ByAgent(GetSettleInstantCardSetLst_ByAgentRt pRt) {
            var _rtn = new GetSettleInstantCardSetLst_ByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantCardSetLst_ByAgentAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSettleInstantRollingV3Rp> GetSettleInstantRollingV3(GetSettleInstantRollingV3Rt pRt) {
            var _rtn = new GetSettleInstantRollingV3Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantRollingV3Async(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSettleInstantRollingV3_ByTranNoRp> GetSettleInstantRollingV3_ByTranNo(GetSettleInstantRollingV3_ByTranNoRt pRt) {
            var _rtn = new GetSettleInstantRollingV3_ByTranNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstantRollingV3_ByTranNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<SetSettleInstantV3Rp> SetSettleInstantV3(SetSettleInstantV3Rt pRt) {
            var _rtn = new SetSettleInstantV3Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSettleInstantV3Async(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<SetSettleInstantV3_ByTranNoRp> SetSettleInstantV3_ByTranNo(SetSettleInstantV3_ByTranNoRt pRt) {
            var _rtn = new SetSettleInstantV3_ByTranNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSettleInstantV3_ByTranNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public GetChip_ByCompNoRp GetChip_ByCompNo(GetChip_ByCompNoRt pRt) {
            GetChip_ByCompNoRp _rtnList = new GetChip_ByCompNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = _client.GetChip_ByCompNo(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetOutLineSettleItemSetRp> GetOutLineSettleItemSet(GetOutLineSettleItemSetRt pRt) {
            GetOutLineSettleItemSetRp _rtnList = new GetOutLineSettleItemSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetOutLineSettleItemSetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetSettleTranComplex_HKDRp> GetSettleTranComplexLst_HKD(GetSettleTranComplexRt pRt) {
            GetSettleTranComplex_HKDRp _rtn = new GetSettleTranComplex_HKDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleTranComplexLst_HKDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleInstant_ChipTranGuidRp> GetSettleInstant_ChipTranGuid(GetSettleInstant_ChipTranGuidRt pRt) {
            GetSettleInstant_ChipTranGuidRp _rtn = new GetSettleInstant_ChipTranGuidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleInstant_ChipTranGuidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentWynnPointSpecialSetLstRp> GetAgentWynnPointSpecialSetLst(GetAgentWynnPointSpecialSetLstRt pRt) {
            GetAgentWynnPointSpecialSetLstRp _rtn = new GetAgentWynnPointSpecialSetLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentWynnPointSpecialSetLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }

        public async Task<GetAgentWynnPointSpecialSetByRowIDRp> GetAgentWynnPointSpecialSetByRowIDRp(GetAgentWynnPointSpecialSetByRowIDRt pRt) {
            GetAgentWynnPointSpecialSetByRowIDRp _rtn = new GetAgentWynnPointSpecialSetByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentWynnPointSpecialSetByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessAgentWynnPointSpecialSetRp> SetProcessAgentWynnPointSpecialSetRp(List<GetAgentWynnPointSpecialSetByRowIDResult> pDate, char pReturnResultSet) {
            SetProcessAgentWynnPointSpecialSetRp _rtn = new SetProcessAgentWynnPointSpecialSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessAgentWynnPointSpecialSetAsync(
                        new SetProcessAgentWynnPointSpecialSetRt() {
                            pData = pDate.ToArray(),
                            pReturnResultSet = pReturnResultSet
                        }
                            );
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetWynnPointByAgentRp> GetWynnPointByAgent(GetWynnPointByAgentRt pRt) {
            GetWynnPointByAgentRp _rtn = new GetWynnPointByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetWynnPointByAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


    }
}
