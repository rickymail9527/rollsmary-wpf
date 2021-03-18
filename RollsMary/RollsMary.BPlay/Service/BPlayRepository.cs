using RollsMary.BPlay.BPlayService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;
using System.Threading.Tasks;

namespace RollsMary.BPlay.Service {

    public class BPlayRepository : IBPlayRepository {

        private BPlayServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            BPlayServiceClient _client = new BPlayServiceClient(_certBaseBinding, ConnectionSet.BPlayEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IBPlayService>(_client);
            return _client;
        }

        //Get
        public async Task<GetBPlaySetRp> GetBPlaySetAsync(GetBPlaySetRt pRt) {
            GetBPlaySetRp _rtn = new GetBPlaySetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlaySetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBPlayTranDtlRp> GetBPlayTranDtlAsync(GetBPlayTranDtlRt pRt) {
            GetBPlayTranDtlRp _rtn = new GetBPlayTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlayTranDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBPlayTranAgentRp> GetBPlayTranAgentAsync(GetBPlayRt pRt) {
            GetBPlayTranAgentRp _rtn = new GetBPlayTranAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlayTranAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_BPlayRp> GetCapitalTran_BPlayAsync(GetBPlayRt pRt) {
            GetCapitalTran_BPlayRp _rtn = new GetCapitalTran_BPlayRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_BPlayAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_BPlayRp> GetIOUTran_BPlayAsync(GetBPlayRt pRt) {
            GetIOUTran_BPlayRp _rtn = new GetIOUTran_BPlayRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUTran_BPlayAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBPlayTranSettleRp> GetBPlayTranSettleAsync(GetBPlayRt pRt) {
            GetBPlayTranSettleRp _rtn = new GetBPlayTranSettleRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlayTranSettleAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBPlayTranDtlInOutRp> GetBPlayTranDtlInOutAsync(GetBPlayRt pRt) {
            GetBPlayTranDtlInOutRp _rtn = new GetBPlayTranDtlInOutRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlayTranDtlInOutAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBPlayCommRp GetBPlayComm(GetBPlayCommRt pRt) {
            GetBPlayCommRp _rtn = new GetBPlayCommRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBPlayComm(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBPlayCommRp> GetBPlayCommAsync(GetBPlayCommRt pRt) {
            GetBPlayCommRp _rtn = new GetBPlayCommRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlayCommAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentBalRp> GetAgentBalAsync(GetAgentBal_BPlay pRt) {
            GetAgentBalRp _rtn = new GetAgentBalRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentBalAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRptBPlayConfirmSheetRp> GetRptBPlayConfirmSheet(GetRptBPlayConfirmSheetRt pRt) {
            var _rtn = new GetRptBPlayConfirmSheetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRptBPlayConfirmSheetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollTran_BPlayRp> GetRollTran_BPlayAsync(GetBPlayRt pRt) {
            GetRollTran_BPlayRp _rtn = new GetRollTran_BPlayRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollTran_BPlayAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetTransferAllTran_BPlayRp> GetTransferAllTran_BPlayAsync(GetTransferAllTran_BPlayRt pRt) {
            GetTransferAllTran_BPlayRp _rtn = new GetTransferAllTran_BPlayRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTransferAllTran_BPlayAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTransferAllTran_BPlayRp GetTransferAllTran_BPlay(GetTransferAllTran_BPlayRt pRt) {
            GetTransferAllTran_BPlayRp _rtn = new GetTransferAllTran_BPlayRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTransferAllTran_BPlay(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBPlayIOURowIDRp GetBPlayIOURowID(GetBPlayIOURowIDRt pRt) {
            GetBPlayIOURowIDRp _rtn = new GetBPlayIOURowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBPlayIOURowID(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }



        //Set
        public SetBPlaySetRp SetBPlaySet(SetBPlaySetRt pRt) {
            SetBPlaySetRp _rtn = new SetBPlaySetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetBPlaySet(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetBPlayRp SetBPlay(SetBPlayRt pRt) {
            SetBPlayRp _rtn = new SetBPlayRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetBPlay(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetBPlaySettleRp SetBPlaySettle(SetBPlaySettleRt pRt) {
            SetBPlaySettleRp _rtn = new SetBPlaySettleRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetBPlaySettle(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetBPlayExchangeRp SetBPlayExchange(SetBPlayExchangeRt pRt) {
            SetBPlayExchangeRp _rtn = new SetBPlayExchangeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetBPlayExchange(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTelebetTranDtlRp GetTelebetTranDtl(GetTelebetTranDtlRt pRt) {
            GetTelebetTranDtlRp _rtn = new GetTelebetTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTelebetTranDtl(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetTelebetTranDtlRp SetTelebetTranDtl(GetTelebetTranDtlResult pData, char pActionType) {
            SetTelebetTranDtlRp _rtn = new SetTelebetTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTelebetTranDtl(
                        new SetTelebetTranDtlRt() {
                            pData = pData,
                            //pUpdateBy = pData.wUpdBy,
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

        public async Task<string> SetBPlaySettleItemSet(SetBPlaySettleItemSetRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetBPlaySettleItemSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBPlaySettleItemSetRp> GetBPlaySettleItemSet(GetBPlaySettleItemSetRt pRt) {
            GetBPlaySettleItemSetRp _rtn = new GetBPlaySettleItemSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlaySettleItemSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipRp> GetChip(GetChipRt pRt) {
            GetChipRp _rtn = new GetChipRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentByCodeRp> GetAgentByCode(GetAgentByCodeRt pRt) {
            GetAgentByCodeRp _rtn = new GetAgentByCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentByCodeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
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

        public async Task<GetBPlayTranCommRateHistoryLstRp> GetBPlayTranCommRateHistoryLstAsync(GetBPlayTranCommRateHistoryLstRt pRt) {
            GetBPlayTranCommRateHistoryLstRp _rtn = new GetBPlayTranCommRateHistoryLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlayTranCommRateHistoryLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBPlayTranCommRateHistoryRp> GetBPlayTranCommRateHistoryAsync(GetBPlayTranCommRateHistoryRt pRt) {
            GetBPlayTranCommRateHistoryRp _rtn = new GetBPlayTranCommRateHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlayTranCommRateHistoryAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBPlayTranCommRateHistoryRp> SetBPlayTranCommRateHistoryAsync(SetBPlayTranCommRateHistoryRt pRt) {
            SetBPlayTranCommRateHistoryRp _rtn = new SetBPlayTranCommRateHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetBPlayTranCommRateHistoryAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public CheckCanBPlayMaxRatioRp CheckCanBPlayMaxRatio(CheckCanBPlayMaxRatioRt pRt) {
            CheckCanBPlayMaxRatioRp _rtn = new CheckCanBPlayMaxRatioRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.CheckCanBPlayMaxRatio(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt) {
            GetBlackListInfoByMatchKeyV2Rp _rtn = new GetBlackListInfoByMatchKeyV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBlackListInfoByMatchKeyV2(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBlackListInfoByMatchKeyV2Rp> GetBlackListInfoByMatchKeyV2Async(GetBlackListInfoByMatchKeyV2Rt pRt) {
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
    }
}