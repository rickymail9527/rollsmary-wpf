using RollsMary.Rolling.RollingService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Rolling.Service {
    public class RollingRepository : IRollingRepository {
        private RollingServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            RollingServiceClient _client = new RollingServiceClient(_certBaseBinding, ConnectionSet.RollingEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IRollingService>(_client);
            return _client;
        }

        public async Task<GetRollTranForUpdateByCageRp> GetRollTranForUpdateByCage(GetRollTranForUpdateByCageRt pRt) {
            GetRollTranForUpdateByCageRp _rtn = new GetRollTranForUpdateByCageRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRollTranForUpdateByCageAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollTranDtlForUpdateRp> GetRollTranDtlForUpdate(long pRollTranTranNo) {
            GetRollTranDtlForUpdateRp _rtn = new GetRollTranDtlForUpdateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollTranDtlForUpdateAsync(new GetRollTranDtlForUpdateRt() { pRollTranTranNo = pRollTranTranNo, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollTranDtlRatioRp> GetRollTranDtlRatio(long pReferRID) {
            GetRollTranDtlRatioRp _rtn = new GetRollTranDtlRatioRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollTranDtlRatioAsync(new GetRollTranDtlRatioRt() { pReferRID = pReferRID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTranForRollingRefRp> GetIOUTranForRollingRef(GetIOUTranForRollingRefRt pRt) {
            GetIOUTranForRollingRefRp _rtn = new GetIOUTranForRollingRefRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUTranForRollingRefAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetIOUTranForRollingUpdateRp GetIOUTranForRollingUpdate(GetIOUTranForRollingUpdateRt pRt) {
            GetIOUTranForRollingUpdateRp _rtn = new GetIOUTranForRollingUpdateRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetIOUTranForRollingUpdate(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentInfoForRollingRp> GetAgentInfoForRolling(GetAgentInfoForRollingRt pRt) {
            GetAgentInfoForRollingRp _rtn = new GetAgentInfoForRollingRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentInfoForRollingAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCounterRollingRollTranRp> GetCounterRollingRollTran(GetCounterRollingRollTranRt pRt) {
            GetCounterRollingRollTranRp _rtn = new GetCounterRollingRollTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCounterRollingRollTranAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetForeignTranDtl_RollingRp> GetForeignTranDtl_Rolling(GetForeignTranDtl_RollingRt pRt) {
            GetForeignTranDtl_RollingRp _rtn = new GetForeignTranDtl_RollingRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetForeignTranDtl_RollingAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetRollingTranDtl(List<GetRollTranDtl_ByRowIDResult> pData, char pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetRollingTranDtlAsync(
                        new SetRollingTranDtlRt() {
                            pData = pData.ToArray(),
                            bActionType = pActionType,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bUsrId = LoginInfo.wUserId
                        });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetTelebetRollingRequestRp> SetTelebetRollingRequest(GetTelebetRollingRequestResult pData, char pActionType) {
            SetTelebetRollingRequestRp _rtn = new SetTelebetRollingRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetRollingRequestAsync(
                        new SetTelebetRollingRequestRt() {
                            pData = pData,
                            pRequestUpdBy = pData.wRequestUpdBy,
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

        public async Task<string> SetRollingTranDtlUpd(List<GetRollTranDtlForUpdateResult> pData) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetRollingTranDtlUpdAsync(
                        new SetRollingTranDtlUpdRt() {
                            pData = pData.ToArray(),
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bUsrId = LoginInfo.wUserId
                        });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCounterBalRp> GetCounterBal(GetCounterBalRt pRt) {
            GetCounterBalRp _rtn = new GetCounterBalRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCounterBalAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCounterChipTranLstRp> GetCounterChipTranLst(GetCounterChipTranLstRt pRt) {
            GetCounterChipTranLstRp _rtn = new GetCounterChipTranLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCounterChipTranLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCounterBalAuditRp> GetCounterBalAudit(GetCounterBalAuditRt pRt) {
            GetCounterBalAuditRp _rtn = new GetCounterBalAuditRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCounterBalAuditAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetOperationCounterBalAuditRp> GetOperationCounterBalAudit(GetOperationCounterBalAuditRt pRt) {
            GetOperationCounterBalAuditRp _rtn = new GetOperationCounterBalAuditRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperationCounterBalAuditAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTranForCounterRp> GetIOUTranForCounter(GetIOUTranForCounterRt pRt) {
            GetIOUTranForCounterRp _rtn = new GetIOUTranForCounterRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUTranForCounterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSpecialIOUTranForCounterRp> GetSpecialIOUTranForCounter(GetSpecialIOUTranForCounterRt pRt) {
            GetSpecialIOUTranForCounterRp _rtn = new GetSpecialIOUTranForCounterRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetSpecialIOUTranForCounterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTranForCounterRp> GetCapitalTranForCounter(GetCapitalTranForCounterRt pRt) {
            GetCapitalTranForCounterRp _rtn = new GetCapitalTranForCounterRp();

            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCapitalTranForCounterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetOperateRollingForCounterRp> GetOperateRollingForCounter(GetOperateRollingForCounterRt pRt) {
            GetOperateRollingForCounterRp _rtn = new GetOperateRollingForCounterRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateRollingForCounterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollTranDtlForCounterRp> GetRollTranDtlForCounter(GetRollTranDtlForCounterRt pRt) {
            GetRollTranDtlForCounterRp _rtn = new GetRollTranDtlForCounterRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRollTranDtlForCounterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipTranForCounterRp> GetChipTranForCounter(GetChipTranForCounterRt pRt) {
            GetChipTranForCounterRp _rtn = new GetChipTranForCounterRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetChipTranForCounterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetCounterChipTranRp> GetCounterChipTran(GetCounterChipTranRt pRt) {
            GetCounterChipTranRp _rtn = new GetCounterChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCounterChipTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetCounterRollInfoRp> GetCounterRollInfo(GetCounterRollInfoRt pRt) {
            GetCounterRollInfoRp _rtn = new GetCounterRollInfoRp();
            using (var _client = CreateClient()) {
                try {
                    // pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCounterRollInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCounterBalDtlRp> GetCounterBalDtl(GetCounterBalDtlRt pRt) {
            GetCounterBalDtlRp _rtn = new GetCounterBalDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCounterBalDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetOperationCounterBal(SetOperationCounterBalRt pRt) {
            string _rtn = String.Empty;
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetOperationCounterBalAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }



        public async Task<string> SetRollingCentreSourceStatus(SetRollingCentreSourceStatusRt pRt) {
            string _rtn = String.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetRollingCentreSourceStatusAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetCounterBalDetailsRp> GetCounterBalDetails(GetCounterBalDetailsRt pRt) {
            GetCounterBalDetailsRp _rtn = new GetCounterBalDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCounterBalDetailsAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetCountbalDtlRp> SetCounterBalDtl(SetCounterBalDtlRt pRt) {
            SetCountbalDtlRp _rtn = new SetCountbalDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetCounterBalDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetRollingTranRp> GetRollingTran(GetRollingTranRt pRt) {
            GetRollingTranRp _rtn = new GetRollingTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRollingTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingTranDtlByTranNoRp> GetRollingTranDtlByTranNo(GetRollingTranDtlByTranNoRt pRt) {
            GetRollingTranDtlByTranNoRp _rtn = new GetRollingTranDtlByTranNoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRollTranDtlByTranNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRollTranDtlByTranNo_PrintRp GetRollTranDtlByTranNo_Print(GetRollingTranDtlByTranNoRt pRt) {
            GetRollTranDtlByTranNo_PrintRp _rtn = new GetRollTranDtlByTranNo_PrintRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetRollTranDtlByTranNo_Print(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollTranDtlByTranNo_CheckOutRp> GetRollTranDtlByTranNo_CheckOut(GetRollingTranDtlByTranNoRt pRt) {
            GetRollTranDtlByTranNo_CheckOutRp _rtn = new GetRollTranDtlByTranNo_CheckOutRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRollTranDtlByTranNo_CheckOutAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCounterRollingPrincipalDtlRp> GetCounterRollingPrincipalDtl(GetCounterRollingPrincipalDtlRt pRt) {
            GetCounterRollingPrincipalDtlRp _rtn = new GetCounterRollingPrincipalDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCounterRollingPrincipalDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<String> UpdateRollTranDtlOperate(UpdateRollTranDtlOperateRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.UpdateRollTranDtlOperateAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<ERollTranRecordInsertXMLRp> ERollTranRecordInsertXML(ERollTranRecordInsertXMLRt pRt) {
            ERollTranRecordInsertXMLRp _rtn = new ERollTranRecordInsertXMLRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.ERollTranRecordInsertXMLAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<UpdateTelbStatusRp> UpdateTelbStatus(UpdateTelbStatusRt pRt) {
            UpdateTelbStatusRp _rtn = new UpdateTelbStatusRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.UpdateTelbStatusAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<PropsChipFundInRp> PropsChipFundIn(PropsChipFundInRt pRt) {
            PropsChipFundInRp _rtn = new PropsChipFundInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.PropsChipFundInAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<String> CounterRollOutSide(CounterRollOutSideRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.CounterRollOutSideAsync(pRt);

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
        public async Task<GetActiveRptRp> GetActiveReport(string pToken) {
            GetActiveRptRp _rtn = new GetActiveRptRp();
            try {
                using (var _client = CreateClient()) {
                    GetExcelExportRt _rt = new GetExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.ActiveRptAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public async Task<GetCompSummaryRp> GetCompSummary(GetCompSummaryRt pRt) {
            GetCompSummaryRp _rtn = new GetCompSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCompSummaryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompSummaryTotalRp> GetCompSummaryTotal(GetCompSummaryTotalRt pRt) {
            GetCompSummaryTotalRp _rtn = new GetCompSummaryTotalRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCompSummaryTotalAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetCounterBal(SetCounterBalRt pRt) {
            string _rtn = String.Empty;
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetCounterBalAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region "CounterBalV2 櫃數表V2"
        /// <summary>
        /// 櫃數表V2 ->金額  Get/Save
        /// </summary>
        public async Task<SetCounterBalV3Rp> SetCounterBalV3Async(SetCounterBalV3Rt pRt) {
            SetCounterBalV3Rp _rtn = new SetCounterBalV3Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bDelayTime = Params.DelayTimeLong;
                    _rtn = await _client.SetCounterBalV3Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// 櫃數表V2 -> ListView轉碼列表
        /// </summary>
        public async Task<GetCounterRollInfoV2Rp> GetCounterRollInfoV2(GetCounterRollInfoV2Rt pRt) {
            GetCounterRollInfoV2Rp _rtn = new GetCounterRollInfoV2Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bDelayTime = Params.DelayTimeLong;
                    _rtn = await _client.GetCounterRollInfoV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// 櫃數表V2 -> 帳戶日結表
        /// </summary>
        public async Task<GetCounterBalAuditV2Rp> GetCounterBalAuditV2(GetCounterBalAuditV2Rt pRt) {
            GetCounterBalAuditV2Rp _rtn = new GetCounterBalAuditV2Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bDelayTime = Params.DelayTimeLong;
                    _rtn = await _client.GetCounterBalAuditV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCounterChipTranV2Rp> GetCounterChipTranV2(GetCounterChipTranV2Rt pRt) {
            GetCounterChipTranV2Rp _rtn = new GetCounterChipTranV2Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bDelayTime = Params.DelayTimeLong;
                    _rtn = await _client.GetCounterChipTranV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCounterCustChipTranRp> GetCounterCustChipTran(GetCounterCustChipTranRt pRt) {
            GetCounterCustChipTranRp _rtn = new GetCounterCustChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bDelayTime = Params.DelayTimeLong;
                    _rtn = await _client.GetCounterCustChipTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// 櫃數表V2-->晚更及非B櫃數表 保存(SelectedShift == "3" && CounterBalV2Rt.pShowType != "B")
        /// </summary>
        public async Task<SetBaseRp> SetCounterBalAuditV2(SetCounterBalAuditV2Rt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetCounterBalAuditV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompSummaryTotal_AppsPayRp> GetCompSummaryTotal_AppsPay(GetCompSummaryTotal_AppsPayRt pRt) {
            GetCompSummaryTotal_AppsPayRp _rtn = new GetCompSummaryTotal_AppsPayRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCompSummaryTotal_AppsPayAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion "CounterBalV2 櫃數表V2"

        public async Task<GetRemoteOperationRp> GetRemoteOperationLst(GetRemoteRollingLstRt pRt) {
            var _rtn = new GetRemoteOperationRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRemoteOperationAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetActionRemoteOperationRp> SetActionRemoteOperation(SetActionRemoteOperationRt pRt) {
            var _rtn = new SetActionRemoteOperationRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetActionRemoteOperationAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetActionRemoteRollingRp> GetActionRemoteRolling(GetActionRemoteRollingRt pRt) {
            var _rtn = new GetActionRemoteRollingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetActionRemoteRollingAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerChipTranForCounterRp> GetCustomerChipTranForCounter(GetCustomerChipTranForCounterRt pRt) {
            var _rtn = new GetCustomerChipTranForCounterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerChipTranForCounterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentBPlayRollInfoRp GetAgentBPlayRollInfo(GetAgentBPlayRollInfoRt pRt) {
            var _rtn = new GetAgentBPlayRollInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentBPlayRollInfo(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRollingCashRp GetRollingCash(GetRollingCashRt pRt) {
            GetRollingCashRp _rtn = new GetRollingCashRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetRollingCash(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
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
        public async Task<GetTelebetRollingRequestRp> GetTelebetRollingRequest(GetTelebetRollingRequestRt pRt) {
            GetTelebetRollingRequestRp _rtn = new GetTelebetRollingRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetRollingRequestAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetCustomerTelebetLog_RollingRp GetCustomerTelebetLog_Rolling(GetCustomerTelebetLog_RollingRt pRt) {
            GetCustomerTelebetLog_RollingRp _rtn = new GetCustomerTelebetLog_RollingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCustomerTelebetLog_Rolling(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessCustExternalRollRp> SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt) {
            SetProcessCustExternalRollRp _rtn = new SetProcessCustExternalRollRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetProcessCustExternalRollAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetCounterRollingCheckOutRp> SetCounterRollingCheckOutAsync(SetCounterRollingCheckOutRt pRt) {
            SetCounterRollingCheckOutRp _rtn = new SetCounterRollingCheckOutRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetCounterRollingCheckOutAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetCounterRollingRp> SetCounterRollingAsync(SetCounterRollingRt pRt) {
            SetCounterRollingRp _rtn = new SetCounterRollingRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetCounterRollingAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollTranTBListRp> GetTbRollingAsync(GetRollTranTBListRt pRt) {
            GetRollTranTBListRp _rtn = new GetRollTranTBListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTbRollingAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetAgentFollowForMDClientRp> SetAgentFollowForMDClientAsync(SetAgentFollowForMDClientRt pRt) {
            SetAgentFollowForMDClientRp _rtn = new SetAgentFollowForMDClientRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetAgentFollowForMDClientAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetQuickTranRequestWithLoginUsrRp> SetQuickTranRequestWithLoginUsrAsync(SetQuickTranRequestWithLoginUsrRt pRt) {
            SetQuickTranRequestWithLoginUsrRp _rtn = new SetQuickTranRequestWithLoginUsrRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetQuickTranRequestWithLoginUsrAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentExtByAgentCodeInRp GetAgentExtByAgentCodeIn(GetAgentExtByAgentCodeInRt pRt) {
            GetAgentExtByAgentCodeInRp _rtn = new GetAgentExtByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetAgentExtByAgentCodeIn(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentExtByAgentCodeInRp> GetAgentExtByAgentCodeInAsync(GetAgentExtByAgentCodeInRt pRt) {
            GetAgentExtByAgentCodeInRp _rtn = new GetAgentExtByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentExtByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSMSIntroduceFollowStaffTemplateTypeRp> GetSMSIntroduceFollowStaffTemplateType(GetSMSIntroduceFollowStaffTemplateTypeRt pRt) {
            GetSMSIntroduceFollowStaffTemplateTypeRp _rtn = new GetSMSIntroduceFollowStaffTemplateTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSMSIntroduceFollowStaffTemplateTypeAsync(pRt);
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

        public GetBPlayTranDtlRp GetBPlayTranDtl(GetBPlayTranDtlRt pRt) {
            GetBPlayTranDtlRp _rtn = new GetBPlayTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBPlayTranDtl(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCounterBalV3_RollingAmtRp> GetCounterBalV3_RollingAmt(GetCounterBalV3_RollingAmtRt pRt) {
            GetCounterBalV3_RollingAmtRp _rtn = new GetCounterBalV3_RollingAmtRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCounterBalV3_RollingAmtAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentIsCreateQualifiedRp> GetAgentIsCreateQualifiedAsync(GetAgentIsCreateQualifiedRt pRt) {
            GetAgentIsCreateQualifiedRp _rtn = new GetAgentIsCreateQualifiedRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentIsCreateQualifiedAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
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
        public async Task<GetRollingCenterLstRp> GetRollingCenterLstAsync(GetRollingCenterLstRt pRt) {
            GetRollingCenterLstRp _rtn = new GetRollingCenterLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingCenterLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetRollingCenterPitLstRp> GetRollingCenterPitLstAsync(GetRollingCenterPitLstRt pRt) {
            GetRollingCenterPitLstRp _rtn = new GetRollingCenterPitLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingCenterPitLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingCenterDetailsLstRp> GetRollingCenterDetailsLstAsync(GetRollingCenterDetailsLstRt pRt) {
            GetRollingCenterDetailsLstRp _rtn = new GetRollingCenterDetailsLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingCenterDetailsLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingCenterSourceHistoryRp> GetRollingCenterSourceHistoryAsync(GetRollingCenterSourceHistoryRt pRt) {
            GetRollingCenterSourceHistoryRp _rtn = new GetRollingCenterSourceHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingCenterSourceHistoryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingCenterSourceHistory_RollingCardRp> GetRollingCenterSourceHistory_RollingCardAsync(GetRollingCenterSourceHistoryRt pRt) {
            GetRollingCenterSourceHistory_RollingCardRp _rtn = new GetRollingCenterSourceHistory_RollingCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingCenterSourceHistory_RollingCardAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingCentreAgentIOURp> GetRollingCentreAgentIOUAsync(GetRollingCentreAgentIOURt pRt) {
            GetRollingCentreAgentIOURp _rtn = new GetRollingCentreAgentIOURp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingCentreAgentIOUAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRollingCentreInfoRp GetRollingCentreInfo(GetRollingCentreInfoRt pRt) {
            GetRollingCentreInfoRp _rtn = new GetRollingCentreInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRollingCentreInfo(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<SetRollingBatchRp> SetRollingV2(SetRollingBatchRt pRt) {
            SetRollingBatchRp _rtn = new SetRollingBatchRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetRollingV2Async(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetRollingBatchGuidByTranNoRp> GetRollingBatchGuidByTranNoAsync(GetRollingBatchGuidByTranNoRt pRt) {
            GetRollingBatchGuidByTranNoRp _rtn = new GetRollingBatchGuidByTranNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingBatchGuidByTranNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetRollingCentreChipIRp> SetRollingCentreChipIAsync(SetRollingCentreChipIRt pRt) {
            SetRollingCentreChipIRp _rtn = new SetRollingCentreChipIRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    pRt.bMainCounter = LoginInfo.wCounterMain;
                    _rtn = await _client.SetRollingCentreChipIAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingCenterSourceHistoryICR_RollingCardRp> GetRollingCenterSourceHistoryICR_RollingCardAsync(GetRollingCenterSourceHistoryICR_RollingCardRt pRt) {
            GetRollingCenterSourceHistoryICR_RollingCardRp _rtn = new GetRollingCenterSourceHistoryICR_RollingCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingCenterSourceHistoryICR_RollingCardAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRollingCenterSourceHistoryICR_RollingCardRp GetRollingCenterSourceHistoryICR_RollingCard(GetRollingCenterSourceHistoryICR_RollingCardRt pRt) {
            GetRollingCenterSourceHistoryICR_RollingCardRp _rtn = new GetRollingCenterSourceHistoryICR_RollingCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRollingCenterSourceHistoryICR_RollingCard(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetRollingCentreChipI_WithdrawRp> SetRollingCentreChipI_WithdrawAsync(SetRollingCentreChipI_WithdrawRt pRt) {
            SetRollingCentreChipI_WithdrawRp _rtn = new SetRollingCentreChipI_WithdrawRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    pRt.bMainCounter = LoginInfo.wCounterMain;
                    _rtn = await _client.SetRollingCentreChipI_WithdrawAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public SetRollingCentreExchangeRp SetRollingCentreExchange(SetRollingCentreExchangeRt pRt) {
            SetRollingCentreExchangeRp _rtn = new SetRollingCentreExchangeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    pRt.bMainCounter = LoginInfo.wCounterMain;
                    _rtn = _client.SetRollingCentreExchange(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetRollingCentreExchangeV2Rp SetRollingCentreExchangeV2(SetRollingCentreExchangeV2Rt pRt) {
            SetRollingCentreExchangeV2Rp _rtn = new SetRollingCentreExchangeV2Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    pRt.bMainCounter = LoginInfo.wCounterMain;
                    _rtn = _client.SetRollingCentreExchangeV2(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUOutstandingByAgentRp> GetIOUOutstandingByAgentAsync(GetIOUOutstandingByAgentRt pRt) {
            GetIOUOutstandingByAgentRp _rtn = new GetIOUOutstandingByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUOutstandingByAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetCardCodeV2Rp> GetCardCodeV2Async(GetCardCodeV2Rt pRt) {
            GetCardCodeV2Rp _rtn = new GetCardCodeV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCardCodeV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetCardCodeV2Rp GetCardCodeV2(GetCardCodeV2Rt pRt) {
            GetCardCodeV2Rp _rtn = new GetCardCodeV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCardCodeV2(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCounterRollingPrincipalDtlForRollingCentreRp> GetCounterRollingPrincipalDtlForRollingCentre(GetCounterRollingPrincipalDtlForRollingCentreRt pRt) {
            GetCounterRollingPrincipalDtlForRollingCentreRp _rtn = new GetCounterRollingPrincipalDtlForRollingCentreRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCounterRollingPrincipalDtlForRollingCentreAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPitRequestListRp> GetPitRequestList(GetPitRequestListRt pRt) {
            GetPitRequestListRp _rtn = new GetPitRequestListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetPitRequestListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPitRequestListCountRp GetPitRequestListCount(GetPitRequestListCountRt pRt) {
            GetPitRequestListCountRp _rtn = new GetPitRequestListCountRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetPitRequestListCount(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPitRequestTransferAllTranRp> GetPitRequestTransferAllTran(GetPitRequestTransferAllTranRt pRt) {
            GetPitRequestTransferAllTranRp _rtn = new GetPitRequestTransferAllTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetPitRequestTransferAllTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetPitRequestCageAction(SetPitRequestCageActionRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetPitRequestCageActionAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<string> SetPitRequestCageIVR(SetPitRequestCageIVRRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetPitRequestCageIVRAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetRollingCentreRtnLastMthRollingRp> SetRollingCentreRtnLastMthRollingAsync(SetRollingCentreRtnLastMthRollingRt pRt) {
            SetRollingCentreRtnLastMthRollingRp _rtn = new SetRollingCentreRtnLastMthRollingRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    pRt.bMainCounter = LoginInfo.wCounterMain;
                    _rtn = await _client.SetRollingCentreRtnLastMthRollingAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRollingCentreExchangeLogRp GetRollingCentreExchangeLog(GetRollingCentreExchangeLogRt pRt) {
            GetRollingCentreExchangeLogRp _rtn = new GetRollingCentreExchangeLogRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetRollingCentreExchangeLog(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingCentreExchangeCurrRp> GetRollingCentreExchangeCurrAsync(GetRollingCentreInfoRt pRt) {
            GetRollingCentreExchangeCurrRp _rtn = new GetRollingCentreExchangeCurrRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRollingCentreExchangeCurrAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetRollingCentreRtnCurrRp SetRollingCentreRtnCurr(SetRollingCentreRtnCurrRt pRt) {
            SetRollingCentreRtnCurrRp _rtn = new SetRollingCentreRtnCurrRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    pRt.bMainCounter = LoginInfo.wCounterMain;
                    _rtn = _client.SetRollingCentreRtnCurr(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPitRequestDtlRp> GetPitRequestDtl(GetPitRequestDtlRt pRt) {
            GetPitRequestDtlRp _rtn = new GetPitRequestDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPitRequestDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingCentreSpecialRatioCheckRp> GetRollingCentreSpecialRatioCheckAsync(GetRollingCentreSpecialRatioCheckRt pRt) {
            GetRollingCentreSpecialRatioCheckRp _rtn = new GetRollingCentreSpecialRatioCheckRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingCentreSpecialRatioCheckAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingCentreRatioRp> GetRollingCentreRatioAsync(GetRollingCentreInfoRt pRt) {
            GetRollingCentreRatioRp _rtn = new GetRollingCentreRatioRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingCentreRatioAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingCentreInOutRp> GetRollingCentreInOutAsync(GetRollingCentreInOutRt pRt) {
            GetRollingCentreInOutRp _rtn = new GetRollingCentreInOutRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingCentreInOutAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetRollingCentreInOutRp SetRollingCentreInOut(SetRollingCentreInOutRt pRt) {
            SetRollingCentreInOutRp _rtn = new SetRollingCentreInOutRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    pRt.bMainCounter = LoginInfo.wCounterMain;
                    _rtn = _client.SetRollingCentreInOut(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingCentrePreCheckOutRp> GetRollingCentrePreCheckOutAsync(GetRollingCentrePreCheckOutRt pRt) {
            GetRollingCentrePreCheckOutRp _rtn = new GetRollingCentrePreCheckOutRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingCentrePreCheckOutAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollTranDtl_ByGuidRp> GetRollTranDtl_ByGuidAsync(GetRollTranDtl_ByGuidRt pRt) {
            GetRollTranDtl_ByGuidRp _rtn = new GetRollTranDtl_ByGuidRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRollTranDtl_ByGuidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRollTranDtl_ByGuidRp GetRollTranDtl_ByGuid(GetRollTranDtl_ByGuidRt pRt) {
            GetRollTranDtl_ByGuidRp _rtn = new GetRollTranDtl_ByGuidRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetRollTranDtl_ByGuid(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRollingSummaryByTranNoRp GetRollingSummaryByTranNo(GetRollingSummaryByTranNoRt pRt) {
            GetRollingSummaryByTranNoRp _rtn = new GetRollingSummaryByTranNoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetRollingSummaryByTranNo(pRt);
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


        public SetRollingCentreResumeRp SetRollingCentreResume(SetRollingCentreResumeRt pRt) {
            SetRollingCentreResumeRp _rtn = new SetRollingCentreResumeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    pRt.bMainCounter = LoginInfo.wCounterMain;
                    _rtn = _client.SetRollingCentreResume(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetRollingCentrePokerRp> SetRollingCentrePokerAsync(SetRollingCentrePokerRt pRt) {
            SetRollingCentrePokerRp _rtn = new SetRollingCentrePokerRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    pRt.bMainCounter = LoginInfo.wCounterMain;
                    _rtn = await _client.SetRollingCentrePokerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingCentreAgentRelateLogRp> GetRollingCentreAgentRelateLogAsync(GetRollingCentreAgentRelateLogRt pRt) {
            GetRollingCentreAgentRelateLogRp _rtn = new GetRollingCentreAgentRelateLogRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    pRt.bMainCounter = LoginInfo.wCounterMain;
                    _rtn = await _client.GetRollingCentreAgentRelateLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetRollingCentreAgentRelateLogRp> SetRollingCentreAgentRelateLogAsync(SetRollingCentreAgentRelateLogRt pRt) {
            SetRollingCentreAgentRelateLogRp _rtn = new SetRollingCentreAgentRelateLogRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    pRt.bMainCounter = LoginInfo.wCounterMain;
                    _rtn = await _client.SetRollingCentreAgentRelateLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region "SUNERP"

        public async Task<GetAgentOverdueMarkerSummaryByAgentCodeInRp> GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt) {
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

        public async Task<GetAgentProfileConditionSetByAgentCodeInRp> GetAgentProfileConditionSetByAgentCodeIn(GetAgentProfileConditionSetByAgentCodeInRt pRt) {
            GetAgentProfileConditionSetByAgentCodeInRp _rtn = new GetAgentProfileConditionSetByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentProfileConditionSetByAgentCodeInAsync(pRt);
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
            pRt.pUuidChipB = "";
            pRt.pUuidRolling = inputGuid;
            pRt.pIsUuidChipB = "N";
            pRt.pIsUuidRolling = "Y";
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

        public async Task<GetPokerAgentRollInfoRp> GetPokerAgentRollInfo(GetPokerAgentRollInfoRt pRt) {
            GetPokerAgentRollInfoRp _rtn = new GetPokerAgentRollInfoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bDelayTime = Params.DelayTimeLong;
                    _rtn = await _client.GetPokerAgentRollInfoAsync(pRt);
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
        #endregion
    }
}
