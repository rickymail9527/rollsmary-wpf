using RollsMary.Others.OthersService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Others.Service {
    public class OthersRepository : IOthersRepository {

        private OthersServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            OthersServiceClient _client = new OthersServiceClient(_certBaseBinding, ConnectionSet.OthersEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IOthersService>(_client);
            return _client;
        }

        public async Task<GetRemittanceTranListRp> GetRemittanceTranList(GetRemittanceTranListRt pRt) {
            GetRemittanceTranListRp _rtn = new GetRemittanceTranListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRemittanceTranListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUWarnSMSRp> GetIOUWarnSMS(GetIOUWarnSMSRt pRt) {
            GetIOUWarnSMSRp _rtn = new GetIOUWarnSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUWarnSMSAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUWarnListRp> GetIOUWarnList(GetIOUWarnListRt pRt) {
            GetIOUWarnListRp _rtn = new GetIOUWarnListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUWarnListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUWarnListRollexRp> GetIOUWarnListRollex(GetIOUWarnListRollexRt pRt) {
            GetIOUWarnListRollexRp _rtn = new GetIOUWarnListRollexRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUWarnListRollexAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetIOUWarn(SetIOUWarnRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetIOUWarnAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetSMS(SetSMSRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSMSAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetUsrSMSTelRp GetUsrSMSTel(GetUsrSMSTelRt pRt) {
            GetUsrSMSTelRp _rtn = new GetUsrSMSTelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUsrSMSTel(pRt);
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

        public async Task<SetBaseRp> SetRemittanceTran(List<GetRemittanceTran_ByRowIDResult> pReminttanceTranData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.SetRemittanceTranAsync(
                        new SetRemittanceTranRt() {
                            pData = pReminttanceTranData.ToArray(),
                            bActionType = pActionType,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            pCompNo = LoginInfo.wCompNo,
                            bCageCodeIn = LoginInfo.wCageCodeIn
                        });
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public SetRemittanceExchangeRp SetRemittanceExchange(SetRemittanceExchangeRt pRt) {
            SetRemittanceExchangeRp _rtn = new SetRemittanceExchangeRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = _client.SetRemittanceExchange(pRt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public async Task<GetRemittanceTran_ByRowIDRp> GetRemittanceTran_ByRowId(long RowID) {
            GetRemittanceTran_ByRowIDRp _rtn = new GetRemittanceTran_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRemittanceTran_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentLevelByUpLvsRp> GetAgentLevelByUpLvs(GetAgentLevelByUpLvsRt pRt) {
            GetAgentLevelByUpLvsRp _rtn = new GetAgentLevelByUpLvsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentLevelByUpLvsAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollingDailyDynamicRp> GetRollingDailyDynamic(GetRollingDailyDynamicRt pRt) {
            GetRollingDailyDynamicRp _rtn = new GetRollingDailyDynamicRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingDailyDynamicAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetRollingDailyShareRp> GetRollingDailyShare(GetRollingDailyShareRt pRt) {
            GetRollingDailyShareRp _rtn = new GetRollingDailyShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingDailyShareAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompanyRp> GetCompany(GetCompanyRt pRt) {
            GetCompanyRp _rtn = new GetCompanyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompanyAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCurrencyRateRp> GetCurrencyRate(string pCurrCode, string pToCurrCode, DateTime? pDate, string pYearMth, string pType, string pIsDefault, int pPageSize, int pPageNum) {
            GetCurrencyRateRp _rtn = new GetCurrencyRateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCurrencyRateAsync(new GetCurrencyRateRt() {
                        pCurrCode = pCurrCode,
                        pToCurrCode = pToCurrCode,
                        pDate = pDate,
                        pYearMth = pYearMth,
                        pType = pType,
                        pIsDefault = pIsDefault,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum
                    });

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<OnlyMsgRp> SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt) {
            var _rp = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetProcessSMSAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rp;
        }

        public async Task<OnlyMsgRp> SetProcessSMSToQueProcs(SetProcessSMSToQueProcsRt pRt) {
            var _rp = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetProcessSMSToQueProcsAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rp;
        }

        public async Task<OnlyMsgRp> SetProcessSMSToQueProcsV2(SetProcessSMSToQueProcsV2Rt pRt) {
            var _rp = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetProcessSMSToQueProcsV2Async(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rp;
        }

        //public async Task<GetCustomerTelebetLogCheckExitRp> GetCustomerTelebetLogCheckExit(GetCustomerTelebetLogCheckExitRt pRt) {
        //    GetCustomerTelebetLogCheckExitRp _rtn = new GetCustomerTelebetLogCheckExitRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetCustomerTelebetLogCheckExitAsync(pRt);
        //        }
        //        catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        //public async Task<GetAgentBPlayRollInfoRp> GetAgentBPlayRollInfo(GetAgentBPlayRollInfoRt pRt) {
        //    GetAgentBPlayRollInfoRp _rtn = new GetAgentBPlayRollInfoRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetAgentBPlayRollInfoAsync(pRt);
        //        }
        //        catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        //public async Task<GetTelbCapitalTranRp> GetTelbCapitalTran(GetTelbCapitalTranRt pRt) {
        //    GetTelbCapitalTranRp _rtn = new GetTelbCapitalTranRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetTelbCapitalTranAsync(pRt);
        //        }
        //        catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        //public async Task<GetTelbIOUTranRp> GetTelbIOUTran(GetTelbIOUTranRt pRt) {
        //    GetTelbIOUTranRp _rtn = new GetTelbIOUTranRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetTelbIOUTranAsync(pRt);
        //        }
        //        catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        public async Task<GetRollingDaily_FilterListRp> GetRollingDaily_FilterList(GetRollingDaily_FilterListRt pRt) {
            var _rtn = new GetRollingDaily_FilterListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollingDaily_FilterListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetJunketLstRp> GetJunketLst(GetJunketLstRt pRt) {
            var _rtn = new GetJunketLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetJunketLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetJunket_ByRowIDRp> GetJunket_ByRowID(long RowID) {
            GetJunket_ByRowIDRp _rtn = new GetJunket_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetJunket_ByRowIDAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetJunket(List<GetJunket_ByRowIDResult> pJunketData, char pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetJunketAsync(new SetJunketRt() { pJunketData = pJunketData.ToArray(), bMainCompNo = LoginInfo.wCompMainNo, bActionType = pActionType });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustExternalRollDtlRp> GetCustExternalRollDtl(GetCustExternalRollDtlRt pRt) {
            GetCustExternalRollDtlRp _rtn = new GetCustExternalRollDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustExternalRollDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustExternalRollLogRp> GetCustExternalRollLog(GetCustExternalRollLogRt pRt) {
            GetCustExternalRollLogRp _rtn = new GetCustExternalRollLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustExternalRollLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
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

        public GetUsrSMSTel_ByAgentCodeInRp GetUsrSMSTel_ByAgentCodeIn(GetUsrSMSTel_ByAgentCodeInRt pRt) {
            GetUsrSMSTel_ByAgentCodeInRp _rtn = new GetUsrSMSTel_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetUsrSMSTel_ByAgentCodeIn(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region Event
        public async Task<GetEventRp> GetEventAsync(GetEventRt pRt) {
            GetEventRp _rtn = new GetEventRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEventAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetEvent_ByExpireDtRp> GetEvent_ByExpireDtAsync(GetEvent_ByExpireDtRt pRt) {
            GetEvent_ByExpireDtRp _rtn = new GetEvent_ByExpireDtRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEvent_ByExpireDtAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetEvent_ByRowIDRp> GetEvent_ByRowIDAsync(GetByRowIdRt pRt) {
            GetEvent_ByRowIDRp _rtn = new GetEvent_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEvent_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetEventDtl_ByEventRidRp> GetEventDtl_ByEventRidAsync(GetByRowIdRt pRt) {
            GetEventDtl_ByEventRidRp _rtn = new GetEventDtl_ByEventRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEventDtl_ByEventRidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetEventGift_ByEventRidRp> GetEventGift_ByEventRidAsync(GetByRowIdRt pRt) {
            GetEventGift_ByEventRidRp _rtn = new GetEventGift_ByEventRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEventGift_ByEventRidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetEventRuleRp GetEventRule() {
            GetEventRuleRp _rtn = new GetEventRuleRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetEventRule();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetGift_ByGiftTypeRp GetGift_ByGiftType(GetGift_ByGiftTypeRt pRt) {
            GetGift_ByGiftTypeRp _rtn = new GetGift_ByGiftTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetGift_ByGiftType(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetGiftTranRp> GetGiftTran(GetGiftTranRt pRt) {
            GetGiftTranRp _rtn = new GetGiftTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGiftTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetGiftTran_ByRowIDRp> GetGiftTran_ByRowIDAsync(GetByRowIdRt pRt) {
            GetGiftTran_ByRowIDRp _rtn = new GetGiftTran_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGiftTran_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetGiftTran_ByAgentCodeInRp> GetGiftTran_ByAgentCodeInAsync(GetGiftTran_ByAgentCodeInRt pRt) {
            GetGiftTran_ByAgentCodeInRp _rtn = new GetGiftTran_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGiftTran_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetGiftTranRedemptionRp> GetGiftTranRedemptionAsync(GetGiftTranRedemptionRt pRt) {
            GetGiftTranRedemptionRp _rtn = new GetGiftTranRedemptionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGiftTranRedemptionAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetGiftTranRedemptionLstRp> GetGiftTranRedemptionLstAsync(GetGiftTranRedemptionLstRt pRt) {
            GetGiftTranRedemptionLstRp _rtn = new GetGiftTranRedemptionLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGiftTranRedemptionLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetEventGift_ByEventDtlRidRp> GetEventGift_ByEventDtlRidAsync(GetByRowIdRt pRt) {
            GetEventGift_ByEventDtlRidRp _rtn = new GetEventGift_ByEventDtlRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEventGift_ByEventDtlRidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetProcessEventRp SetProcessEvent(SetProcessEventRt pRt) {
            SetProcessEventRp _rtn = new SetProcessEventRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetProcessEvent(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetGiftTranRedemptionCentreRp SetGiftTranRedemptionCentre(SetGiftTranRedemptionCentreRt pRt) {
            SetGiftTranRedemptionCentreRp _rtn = new SetGiftTranRedemptionCentreRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetGiftTranRedemptionCentre(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetCalGiftTran_AgentRp SetCalGiftTran_Agent(SetCalGiftTran_AgentRt pRt) {
            SetCalGiftTran_AgentRp _rtn = new SetCalGiftTran_AgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetCalGiftTran_Agent(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetLIMOBookingRp SetLIMOBooking(SetLIMOBookingRt pRt) {
            SetLIMOBookingRp _rtn = new SetLIMOBookingRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetLIMOBooking(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        public async Task<GetMDCashAgentInfoRp> GetMDCashAgentInfo(GetMDCashAgentInfoRt pRt) {
            GetMDCashAgentInfoRp _rtn = new GetMDCashAgentInfoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetMDCashAgentInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMDCreditAgentInfoRp> GetMDCreditAgentInfo(GetMDCreditAgentInfoRt pRt) {
            GetMDCreditAgentInfoRp _rtn = new GetMDCreditAgentInfoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetMDCreditAgentInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMDTeamTargetInfoRp> GetMDTeamTargetInfo(GetMDTeamTargetInfoRt pRt) {
            GetMDTeamTargetInfoRp _rtn = new GetMDTeamTargetInfoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetMDTeamTargetInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTargetRollingRp GetTargetRolling(GetTargetRollingRt pRt) {
            GetTargetRollingRp _rtn = new GetTargetRollingRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetTargetRolling(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetTargetRollingRp SetTargetRolling(SetTargetRollingRt pRt) {
            SetTargetRollingRp _rtn = new SetTargetRollingRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetTargetRolling(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetShiftUserLstRp GetShiftUserLst(GetShiftUserLstRt pRt) {
            GetShiftUserLstRp _rtn = new GetShiftUserLstRp();
            using (var _client = CreateClient()) {
                try {

                    _rtn = _client.GetShiftUserLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetShiftUserLstRp SetShiftUserLst(SetShiftUserLstRt pRt) {
            SetShiftUserLstRp _rtn = new SetShiftUserLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetShiftUserLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetOfflineOALstRp> GetOfflineOALstAsync(GetOfflineOALstRt pRt) {
            GetOfflineOALstRp _rtn = new GetOfflineOALstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetOfflineOALstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetOfflineOARp> GetOfflineOAAsync(GetOfflineOARt pRt) {
            GetOfflineOARp _rtn = new GetOfflineOARp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetOfflineOAAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetOfflineOARp> SetOfflineOAAsync(SetOfflineOARt pRt) {
            SetOfflineOARp _rtn = new SetOfflineOARp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetOfflineOAAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetOfflineOALstRp GetOfflineOALst(GetOfflineOALstRt pRt) {
            GetOfflineOALstRp _rtn = new GetOfflineOALstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetOfflineOALst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetOfflineOARp GetOfflineOA(GetOfflineOARt pRt) {
            GetOfflineOARp _rtn = new GetOfflineOARp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetOfflineOA(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetOfflineOARp SetOfflineOA(SetOfflineOARt pRt) {
            SetOfflineOARp _rtn = new SetOfflineOARp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetOfflineOA(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetIISOfflineBatchLstRp GetIISOfflineBatchLst() {
            GetIISOfflineBatchLstRp _rtn = new GetIISOfflineBatchLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetIISOfflineBatchLst();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetIOUTranOALstRp GetIOUTranOALst(GetIOUTranOALstRt pRt) {
            GetIOUTranOALstRp _rtn = new GetIOUTranOALstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetIOUTranOALst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

    }
}
