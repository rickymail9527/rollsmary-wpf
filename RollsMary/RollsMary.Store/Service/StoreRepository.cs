using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.Store.StoreService;
using System;
using System.Threading.Tasks;

namespace RollsMary.Store.Service {
    public class StoreRepository : IStoreRepository {
        private StoreServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            StoreServiceClient _client = new StoreServiceClient(_certBaseBinding, ConnectionSet.StoreEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IStoreService>(_client);
            return _client;
        }

        public async Task<GetChipTranRp> GetChipTranAsync(GetChipTranRt pGetChipTranRt) {
            GetChipTranRp _rtn = new GetChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTranAsync(pGetChipTranRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentChipsByCageRp> GetAgentChipsByCageAsync(GetAgentChipsByCageRt pGetAgentChipsByCageRt) {
            GetAgentChipsByCageRp _rtn = new GetAgentChipsByCageRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentChipsByCageAsync(pGetAgentChipsByCageRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUOutstandingByAgentRp> GetIOUOutstandingByAgentAsync(GetIOUOutstandingByAgentRt pGetIOUOutstandingByAgentRt) {
            GetIOUOutstandingByAgentRp _rtn = new GetIOUOutstandingByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUOutstandingByAgentAsync(pGetIOUOutstandingByAgentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUOutstandingByAgent_IOUStoreRp> GetIOUOutstandingByAgent_IOUStoreAsync(GetIOUOutstandingByAgentRt pGetIOUOutstandingByAgentRt) {
            GetIOUOutstandingByAgent_IOUStoreRp _rtn = new GetIOUOutstandingByAgent_IOUStoreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUOutstandingByAgent_IOUStoreAsync(pGetIOUOutstandingByAgentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipIIOURefNo_ByAgentRp> GetChipIIOURefNo_ByAgentAsync(GetChipIIOURefNo_ByAgentRt pGetChipIIOURefNo_ByAgentRt) {
            GetChipIIOURefNo_ByAgentRp _rtn = new GetChipIIOURefNo_ByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipIIOURefNo_ByAgentAsync(pGetChipIIOURefNo_ByAgentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipIIOURefNo_ByAgentAllRp> GetChipIIOURefNo_ByAgentAllAsync(GetChipIIOURefNo_ByAgentRt pGetChipIIOURefNo_ByAgentRt) {
            GetChipIIOURefNo_ByAgentAllRp _rtn = new GetChipIIOURefNo_ByAgentAllRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipIIOURefNo_ByAgentAllAsync(pGetChipIIOURefNo_ByAgentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_StoreRp> GetCapitalTran_StoreAsync(GetCapitalTran_StoreRt pRt) {
            GetCapitalTran_StoreRp _rtn = new GetCapitalTran_StoreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_StoreAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_Store_RowIDRp> GetCapitalTran_Store_RowIDAsync(long RowID) {
            GetCapitalTran_Store_RowIDRp _rtn = new GetCapitalTran_Store_RowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_Store_RowIDAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_Store_RefNoRp> GetCapitalTran_Store_RefNoAsync(GetCapitalTran_Store_RefNoRt pRt) {
            GetCapitalTran_Store_RefNoRp _rtn = new GetCapitalTran_Store_RefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_Store_RefNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipTran_RowIDRp> GetChipTran_RowIDAsync(long RowID) {
            GetChipTran_RowIDRp _rtn = new GetChipTran_RowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTran_RowIDAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipTran_RefNoRp> GetChipTran_RefNoAsync(GetChipTran_RefNoRt pRt) {
            GetChipTran_RefNoRp _rtn = new GetChipTran_RefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTran_RefNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOU_OSListRp> GetIOU_OSListAsync(GetIOU_OSListRt pRt) {
            GetIOU_OSListRp _rtn = new GetIOU_OSListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOU_OSListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentByCodeInRp> GetAgentByCodeIn(GetAgentByCodeInRt pRt) {
            GetAgentByCodeInRp _rtn = new GetAgentByCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentByCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMonthlyInterestWorkListRp> GetMonthlyInterestWorkList(GetMonthlyInterestWorkListRt pRt) {
            GetMonthlyInterestWorkListRp _rtn = new GetMonthlyInterestWorkListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMonthlyInterestWorkListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMonthlyInterestWorkPartialPointListRp> GetMonthlyInterestWorkPartialPointList(GetMonthlyInterestWorkPartialPointListRt pRt) {
            GetMonthlyInterestWorkPartialPointListRp _rtn = new GetMonthlyInterestWorkPartialPointListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMonthlyInterestWorkPartialPointListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<RollsMary.Store.StoreService.SetProcessMonthlyInterestRp> SetProcessMonthlyInterest(SetProcessMonthlyInterestRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.SetProcessMonthlyInterestAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

        }

        public async Task<GetChipTranWithSameRefNoRp> GetChipTranWithSameRefNo(GetChipTranWithSameRefNoRt pRt) {
            GetChipTranWithSameRefNoRp _rtn = new GetChipTranWithSameRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTranWithSameRefNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentAuthByCodeInRp> GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt) {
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

        public async Task<GetIOUTran_ByRowID_StoreRp> GetIOUTran_ByRowID_Store(GetIOUTran_ByRowID_StoreRt pRt) {
            GetIOUTran_ByRowID_StoreRp _rtn = new GetIOUTran_ByRowID_StoreRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUTran_ByRowID_StoreAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipTran_BySearchRp> GetChipTran_BySearch(GetChipTran_BySearchRt pRt) {
            GetChipTran_BySearchRp _rtn = new GetChipTran_BySearchRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTran_BySearchAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTranWithSameRefNoRp> GetCapitalTranWithSameRefNo(string pRefNo, long pRowId) {
            GetCapitalTranWithSameRefNoRp _rtn = new GetCapitalTranWithSameRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTranWithSameRefNoAsync(new GetCapitalTranWithSameRefNoRt() { pRefNo = pRefNo, pRowId = pRowId, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_ByAgent_HoldRp> GetCapitalTran_ByAgent_HoldAsync(GetCapitalTranRt pRt) {
            GetCapitalTran_ByAgent_HoldRp _rtn = new GetCapitalTran_ByAgent_HoldRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_ByAgent_HoldAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_ByAgent_MthRp> GetCapitalTran_ByAgent_MthAsync(GetCapitalTranRt pRt) {
            GetCapitalTran_ByAgent_MthRp _rtn = new GetCapitalTran_ByAgent_MthRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_ByAgent_MthAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_ByAgent_StoreRp> GetCapitalTran_ByAgent_StoreAsync(GetCapitalTranRt pRt) {
            GetCapitalTran_ByAgent_StoreRp _rtn = new GetCapitalTran_ByAgent_StoreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_ByAgent_StoreAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUAllowFreeze_ByAgentRp> GetIOUAllowFreeze_ByAgentAsync(GetCapitalTranRt pRt) {
            GetIOUAllowFreeze_ByAgentRp _rtn = new GetIOUAllowFreeze_ByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUAllowFreeze_ByAgentAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_ByAgent_FreezeRp> GetCapitalTran_ByAgent_FreezeAsync(GetCapitalTranRt pRt) {
            GetCapitalTran_ByAgent_FreezeRp _rtn = new GetCapitalTran_ByAgent_FreezeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_ByAgent_FreezeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_ByAgent_GroupMRp> GetCapitalTran_ByAgent_GroupMAsync(GetCapitalTranRt pRt) {
            GetCapitalTran_ByAgent_GroupMRp _rtn = new GetCapitalTran_ByAgent_GroupMRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_ByAgent_GroupMAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GenAccessTokenRp> GenAccessToken(string pParam) {
            GenAccessTokenRp _rtn = new GenAccessTokenRp();
            using (var _client = CreateClient()) {
                try {
                    GenAccessTokenRt _rt = new GenAccessTokenRt() { pParam = pParam, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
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
                    _rtn = await _client.ExcelExportAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public async Task<GetIOUTran_RptAustRp> GetIOUTran_RptAust(GetIOUTran_RptAustRt pRt) {
            GetIOUTran_RptAustRp _rtn = new GetIOUTran_RptAustRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUTran_RptAustAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPrintData_IOUTranRp> GetPrintData_IOUTran(GetPrintData_IOUTranRt pRt) {
            GetPrintData_IOUTranRp _rtn = new GetPrintData_IOUTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPrintData_IOUTranAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentHoldAmount_ByCurrCodeRp> GetAgentHoldAmount_ByCurrCodeAsync(GetAgentChipsByCageRt pRt) {
            GetAgentHoldAmount_ByCurrCodeRp _rtn = new GetAgentHoldAmount_ByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentHoldAmount_ByCurrCodeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditTranCapitalAmtRp> GetCreditTranCapitalAmtAsync(GetCreditTranCapitalAmtRt pRt) {
            GetCreditTranCapitalAmtRp _rtn = new GetCreditTranCapitalAmtRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditTranCapitalAmtAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetChipTranDtlTelebetRp> SetChipTranDtlTelebetAsync(SetChipTranDtlTelebetRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.SetChipTranDtlTelebetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

        }

        public async Task<GetChipTranMapping_ByAgentRp> GetChipTranMapping_ByAgentAsync(GetChipTranMapping_ByAgentRt pRt) {
            GetChipTranMapping_ByAgentRp _rtn = new GetChipTranMapping_ByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTranMapping_ByAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipTranMapping_ByChipTranRIDRp> GetChipTranMapping_ByChipTranRIDAsync(GetChipTranMapping_ByChipTranRIDRt pRt) {
            GetChipTranMapping_ByChipTranRIDRp _rtn = new GetChipTranMapping_ByChipTranRIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTranMapping_ByChipTranRIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollTranForGroupMarkerInfoRp> GetRollTranForGroupMarkerInfoAsync(GetRollTranForGroupMarkerInfoRt pRt) {
            GetRollTranForGroupMarkerInfoRp _rtn = new GetRollTranForGroupMarkerInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollTranForGroupMarkerInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetGroupMarkerInfo_ByAgentRp> GetGroupMarkerInfo_ByAgentAsync(GetGroupMarkerInfo_ByAgentRt pRt) {
            GetGroupMarkerInfo_ByAgentRp _rtn = new GetGroupMarkerInfo_ByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGroupMarkerInfo_ByAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetWinLossDtlForGroupMarkerInfoRp> GetWinLossDtlForGroupMarkerInfoAsync(GetWinLossDtlForGroupMarkerInfoRt pRt) {
            GetWinLossDtlForGroupMarkerInfoRp _rtn = new GetWinLossDtlForGroupMarkerInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetWinLossDtlForGroupMarkerInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetPropsChipTranRp> SetPropsChipTran(GetPropsChipTran_StoreResult pData, char pActionType) {
            SetPropsChipTranRp _rtn = new SetPropsChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetPropsChipTranAsync(
                        new SetPropsChipTranRt() {
                            pData = pData,
                            pUpdateBy = pData.wUpdBy,
                            bActionType = pActionType,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bCageCodeIn = LoginInfo.wCageCodeIn

                        }
                        );
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranDtlRp> GetTelebetTranDtl(GetTelebetTranDtlRt pRt) {
            GetTelebetTranDtlRp _rtn = new GetTelebetTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetPropsChipTranListByRowIDRp> GetTelebetPropsChipTranListByRowID(GetTelebetPropsChipTranListByRowIDRt pRt) {
            GetTelebetPropsChipTranListByRowIDRp _rtn = new GetTelebetPropsChipTranListByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetPropsChipTranListByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetTelebetTranDtlRp> SetTelebetTranDtl(GetTelebetTranDtlResult pData, string pFunctionCD, string pIsEasyBetFlow, char pActionType) {
            SetTelebetTranDtlRp _rtn = new SetTelebetTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetTranDtlAsync(
                        new SetTelebetTranDtlRt() {
                            pData = pData,
                            pFunctionCD = pFunctionCD,
                            bActionType = pActionType,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bCageCodeIn = LoginInfo.wCageCodeIn,
                            pIsEastBetNewFlow = pIsEasyBetFlow
                        }
                        );
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public string SetBatchMonthlyInterest(SetProcessMonthlyInterestRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.SetBatchMonthlyInterest(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
        }

        public async Task<SetChipTranMappingRp> SetChipTranMapping(SetChipTranMappingRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.SetChipTranMappingAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

        }

        public async Task<GetTelebetAgentWalletTranByRowIDRp> GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt) {
            GetTelebetAgentWalletTranByRowIDRp _rtn = new GetTelebetAgentWalletTranByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetAgentWalletTranByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIVRActionVerifyRequestDtlByRid_StoreRp> GetIVRActionVerifyRequestDtlByRid_Store(GetIVRActionVerifyRequestDtlByRid_StoreRt pRt) {
            GetIVRActionVerifyRequestDtlByRid_StoreRp _rtn = new GetIVRActionVerifyRequestDtlByRid_StoreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIVRActionVerifyRequestDtlByRid_StoreAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }

            }
            return _rtn;
        }
        public async Task<SetIVRActionVerifyRequestDtlRp> SetIVRActionVerifyRequestDtl(SetIVRActionVerifyRequestDtlRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.SetIVRActionVerifyRequestDtlAsync(pRt);
                } catch (Exception _ex) {

                    throw _ex;
                }
            }
        }
        public async Task<SetProcessTelebetAgentWalletTranRp> SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.SetProcessTelebetAgentWalletTranAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

        }

        public GetAgentIsCreateQualifiedRp GetAgentIsCreateQualified(GetAgentIsCreateQualifiedRt pRt) {
            GetAgentIsCreateQualifiedRp _rtn = new GetAgentIsCreateQualifiedRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentIsCreateQualified(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> CheckAgentIsCreateQualified(CheckAgentIsCreateQualifiedRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.CheckAgentIsCreateQualifiedAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetBPlayTranDtl_StoreRp> GetBPlayTranDtl_StoreAsync(GetBPlayTranDtl_StoreRt pRt) {
            GetBPlayTranDtl_StoreRp _rtn = new GetBPlayTranDtl_StoreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlayTranDtl_StoreAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBlackListInfoByMatchKeyV2Rp> GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt) {
            GetBlackListInfoByMatchKeyV2Rp _rtn = new GetBlackListInfoByMatchKeyV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBlackListInfoByMatchKeyV2Async(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }


        public GetAgentDailyCashOutRp GetAgentDailyCashOut(GetAgentDailyCashOutRt pRt) {
            GetAgentDailyCashOutRp _rtn = new GetAgentDailyCashOutRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentDailyCashOut(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        //public async Task<GetUsrSMSTel_CountTelRp> GetUsrSMSTel_CountTelAsync(GetUsrSMSTel_CountTelRt pRt) {
        //    GetUsrSMSTel_CountTelRp _rtn = new GetUsrSMSTel_CountTelRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetUsrSMSTel_CountTelAsync(pRt);
        //        } catch (Exception _ex) {
        //            throw _ex;
        //        }
        //    }
        //    return _rtn;
        //}

        #region "SUNERP"
        public async Task<SendOpTeleBetMonitoringSMSRp> SendOpTeleBetMonitoringSMSAsync(SendOpTeleBetMonitoringSMSRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.SendOpTeleBetMonitoringSMSAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
        }

        public async Task<GetAgentOverdueMarkerSummaryByAgentCodeInRp> GetAgentOverdueMarkerSummaryByAgentCodeInAsync(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt) {
            GetAgentOverdueMarkerSummaryByAgentCodeInRp _rtn = new GetAgentOverdueMarkerSummaryByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentOverdueMarkerSummaryByAgentCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentProfileHoldChipTranListRp> GetAgentProfileHoldChipTranListAsync(GetAgentProfileHoldChipTranListRt pRt) {
            GetAgentProfileHoldChipTranListRp _rtn = new GetAgentProfileHoldChipTranListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentProfileHoldChipTranListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetTelebetPropsChipTranByRowIdRp> SetTelebetPropsChipTranByRowIdAsync(long telebetPropsChipRowId, string inputGuid, long pUpdBy) {
            SetTelebetPropsChipTranByRowIdRp _rtn = new SetTelebetPropsChipTranByRowIdRp();

            SetTelebetPropsChipTranByRowIdRt pRt = new SetTelebetPropsChipTranByRowIdRt();

            pRt.pRowID = telebetPropsChipRowId;
            pRt.pUuidChipB = inputGuid;
            pRt.pUuidRolling = "";
            pRt.pIsUuidChipB = "Y";
            pRt.pIsUuidRolling = "N";
            pRt.pUpdBy = pUpdBy;

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetPropsChipTranByRowIdAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetProgramCentreAgentRp> GetProgramCentreAgentAsync(GetProgramCentreAgentRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bDelayTime = Params.DelayTimeLong;
                    return await _client.GetProgramCentreAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public async Task<SendSunERPSMSResultRp> SendSunERPSMSResultAsync(SendSunERPSMSResultRt pRt) {
            SendSunERPSMSResultRp _rtn = new SendSunERPSMSResultRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SendSunERPSMSResultAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingApplication_ByAgentCodeInRp> GetRollingApplication_ByAgentCodeInAsync(GetRollingApplication_ByAgentCodeInRt pRt) {
            GetRollingApplication_ByAgentCodeInRp _rtn = new GetRollingApplication_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingApplication_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingApplicationAgent_ByAPPRIDRp> GetRollingApplicationAgent_ByAPPRIDAsync(GetRollingApplicationAgent_ByAPPRIDRt pRt) {
            GetRollingApplicationAgent_ByAPPRIDRp _rtn = new GetRollingApplicationAgent_ByAPPRIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingApplicationAgent_ByAPPRIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion
    }
}
