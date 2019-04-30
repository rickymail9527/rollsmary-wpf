using RollsMary.CreditControl.CreditControlService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.CreditControl.Service {
    public class CreditControlRepository : ICreditControlRepository {
        private CreditControlServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            CreditControlServiceClient _client = new CreditControlServiceClient(_certBaseBinding, ConnectionSet.CreditControlEndpointAddress);
            Share.Utils.ConfigureCustomBinding<ICreditControlService>(_client);
            return _client;
        }

        public GetCreditControlAgentListRp GetCreditControlAgentList(GetCreditControlAgentListRt pGetCreditControlAgentListRt) {
            GetCreditControlAgentListRp _rtn = new GetCreditControlAgentListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControlAgentList(pGetCreditControlAgentListRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCreditControlAgentListV2Rp GetCreditControlAgentListV2(GetCreditControlAgentListV2Rt pGetCreditControlAgentListV2Rt) {
            GetCreditControlAgentListV2Rp _rtn = new GetCreditControlAgentListV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControlAgentListV2(pGetCreditControlAgentListV2Rt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }
        public async Task<GetCreditControlAgentListRp> GetCreditControlAgentListAsync(GetCreditControlAgentListRt pGetCreditControlAgentListRt) {
            GetCreditControlAgentListRp _rtn = new GetCreditControlAgentListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentListAsync(pGetCreditControlAgentListRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgentListV2Rp> GetCreditControlAgentListV2Async(GetCreditControlAgentListV2Rt pGetCreditControlAgentListV2Rt) {
            GetCreditControlAgentListV2Rp _rtn = new GetCreditControlAgentListV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentListV2Async(pGetCreditControlAgentListV2Rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgentContactHistoryRp> GetCreditControlAgentContactHistoryAsync(GetCreditControlAgentContactHistoryRt pGetCreditControlAgentContactHistoryRt) {
            GetCreditControlAgentContactHistoryRp _rtn = new GetCreditControlAgentContactHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentContactHistoryAsync(pGetCreditControlAgentContactHistoryRt);

                    foreach (GetCreditControlAgentContactHistoryResult item in _rtn.wLst) {
                        if (item.wLabel != null) {
                            foreach (string LabelKey in item.wLabel.Split(',')) {
                                item.wLabel_Display = item.wLabel_Display +
                                    Share.Global.OptionLst.CreditControlContactLabelLst.Options.Where(q => q.Key == LabelKey).Select(s => s.Title).FirstOrDefault() + " ";
                            }
                        }
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgentContactHistoryV2Rp> GetCreditControlAgentContactHistoryV2Async(GetCreditControlAgentContactHistoryV2Rt pGetCreditControlAgentContactHistoryV2Rt) {
            GetCreditControlAgentContactHistoryV2Rp _rtn = new GetCreditControlAgentContactHistoryV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentContactHistoryV2Async(pGetCreditControlAgentContactHistoryV2Rt);

                    foreach (GetCreditControlAgentContactHistoryV2Result item in _rtn.wLst) {
                        if (item.wLabel != null) {
                            foreach (string LabelKey in item.wLabel.Split(',')) {
                                item.wLabel_Display = item.wLabel_Display +
                                    Share.Global.OptionLst.CreditControlContactLabelLst.Options.Where(q => q.Key == LabelKey).Select(s => s.Title).FirstOrDefault() + " ";
                            }
                        }
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCreditControlAgentContactHistoryV2Rp GetCreditControlAgentContactHistoryV2(GetCreditControlAgentContactHistoryV2Rt pGetCreditControlAgentContactHistoryV2Rt) {
            GetCreditControlAgentContactHistoryV2Rp _rtn = new GetCreditControlAgentContactHistoryV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControlAgentContactHistoryV2(pGetCreditControlAgentContactHistoryV2Rt);
                    foreach (GetCreditControlAgentContactHistoryV2Result item in _rtn.wLst) {
                        if (item.wLabel != null) {
                            foreach (string LabelKey in item.wLabel.Split(',')) {
                                item.wLabel_Display = item.wLabel_Display +
                                    Share.Global.OptionLst.CreditControlContactLabelLst.Options.Where(q => q.Key == LabelKey).Select(s => s.Title).FirstOrDefault() + " ";
                            }
                        }
                    }
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }
        public async Task<GetCreditControlAgentContactPersonRp> GetCreditControlAgentContactPersonAsync(GetCreditControlAgentContactPersonRt pGetCreditControlAgentContactPersonRt) {
            GetCreditControlAgentContactPersonRp _rtn = new GetCreditControlAgentContactPersonRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentContactPersonAsync(pGetCreditControlAgentContactPersonRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgentDocumentRp> GetCreditControlAgentDocumentAsync(GetCreditControlAgentDocumentRt pGetCreditControlAgentDocumentRt) {
            GetCreditControlAgentDocumentRp _rtn = new GetCreditControlAgentDocumentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentDocumentAsync(pGetCreditControlAgentDocumentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgentIOUOutstandingRp> GetCreditControlAgentIOUOutstandingAsync(GetCreditControlAgentIOUOutstandingRt pGetCreditControlAgentIOUOutstandingRt) {
            GetCreditControlAgentIOUOutstandingRp _rtn = new GetCreditControlAgentIOUOutstandingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentIOUOutstandingAsync(pGetCreditControlAgentIOUOutstandingRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlContact_ByRowIDRp> GetCreditControlContact_ByRowIDAsync(GetByRowIdRt pRowID) {
            GetCreditControlContact_ByRowIDRp _rtn = new GetCreditControlContact_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlContact_ByRowIDAsync(pRowID);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlContact_ByAgentCodeInRp> GetCreditControlContact_ByAgentCodeInAsync(GetCreditControlContact_ByAgentCodeInRt pRt) {
            GetCreditControlContact_ByAgentCodeInRp _rtn = new GetCreditControlContact_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlContact_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControl_AgentCreditRp> GetCreditControl_AgentCreditAsync(GetCreditControl_AgentCreditRt pGetCreditControl_AgentCreditRt) {
            GetCreditControl_AgentCreditRp _rtn = new GetCreditControl_AgentCreditRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControl_AgentCreditAsync(pGetCreditControl_AgentCreditRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgentIOUReturnRp> GetCreditControlAgentIOUReturnAsync(GetCreditControlAgentIOUOutstandingRt pRt) {
            GetCreditControlAgentIOUReturnRp _rtn = new GetCreditControlAgentIOUReturnRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentIOUReturnAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCreditControlBookmarkRp GetCreditControlBookmark(GetCreditControlBookmarkRt pGetCreditControlBookmarkRt) {
            GetCreditControlBookmarkRp _rtn = new GetCreditControlBookmarkRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControlBookmark(pGetCreditControlBookmarkRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgentStoreRp> GetCreditControlAgentStoreAsync(GetCreditControlAgentIOUOutstandingRt pRt) {
            GetCreditControlAgentStoreRp _rtn = new GetCreditControlAgentStoreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentStoreAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgent_PenaltyRp> GetCreditControlAgent_PenaltyAsync(GetCreditControlAgent_PenaltyRt pRt) {
            GetCreditControlAgent_PenaltyRp _rtn = new GetCreditControlAgent_PenaltyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgent_PenaltyAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCreditControl_FreezeRp GetCreditControl_Freeze(GetCreditControl_FreezeRt pRt) {
            GetCreditControl_FreezeRp _rtn = new GetCreditControl_FreezeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControl_Freeze(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControl_FreezeRp> GetCreditControl_FreezeAsync(GetCreditControl_FreezeRt pRt) {
            GetCreditControl_FreezeRp _rtn = new GetCreditControl_FreezeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControl_FreezeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCreditControl_FreezeV2Rp GetCreditControl_FreezeV2(GetCreditControl_FreezeRt pRt) {
            GetCreditControl_FreezeV2Rp _rtn = new GetCreditControl_FreezeV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControl_FreezeV2(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControl_FreezeV2Rp> GetCreditControl_FreezeV2Async(GetCreditControl_FreezeRt pRt) {
            GetCreditControl_FreezeV2Rp _rtn = new GetCreditControl_FreezeV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControl_FreezeV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCreditControl_FreezeDtlRp GetCreditControl_FreezeDtl(GetCreditControl_FreezeDtlRt pRt) {
            GetCreditControl_FreezeDtlRp _rtn = new GetCreditControl_FreezeDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControl_FreezeDtl(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControl_FreezeDtlRp> GetCreditControl_FreezeDtlAsync(GetCreditControl_FreezeDtlRt pRt) {
            GetCreditControl_FreezeDtlRp _rtn = new GetCreditControl_FreezeDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControl_FreezeDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAssessRp> GetCreditControlAssessAsync(GetCreditControlAssessRt pRt) {
            GetCreditControlAssessRp _rtn = new GetCreditControlAssessRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAssessAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetCreditControlAssessV2Rp> GetCreditControlAssessV2Async(GetCreditControlAssessV2Rt pRt) {
            GetCreditControlAssessV2Rp _rtn = new GetCreditControlAssessV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAssessV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCreditControlAssessV2Rp GetCreditControlAssessV2(GetCreditControlAssessV2Rt GetCreditControlAssessV2Rt) {
            GetCreditControlAssessV2Rp _rtn = new GetCreditControlAssessV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControlAssessV2(GetCreditControlAssessV2Rt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAssess_ByRowIDRp> GetCreditControlAssess_ByRowIDAsync(GetByRowIdRt pRt) {
            GetCreditControlAssess_ByRowIDRp _rtn = new GetCreditControlAssess_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAssess_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgentRp> GetCreditControlAgentAsync(GetCreditControlAgentRt pRt) {
            GetCreditControlAgentRp _rtn = new GetCreditControlAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControl_AgentAuthRp> GetCreditControl_AgentAuthAsync(GetCreditControl_AgentAuthRt pRt) {
            GetCreditControl_AgentAuthRp _rtn = new GetCreditControl_AgentAuthRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControl_AgentAuthAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCreditControl_BAmountByCurrCodeRp GetCreditControl_BAmountByCurrCode(GetCreditControl_BAmountByCurrCodeRt pRt) {
            GetCreditControl_BAmountByCurrCodeRp _rtn = new GetCreditControl_BAmountByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCreditControl_BAmountByCurrCode(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControl_AmountByCurrCodeRp> GetCreditControl_AmountByCurrCodeAsync(GetCreditControl_AmountByCurrCodeRt pRt) {
            GetCreditControl_AmountByCurrCodeRp _rtn = new GetCreditControl_AmountByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControl_AmountByCurrCodeAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCreditControl_HoldChipAmtByCurrCodeRp GetCreditControl_HoldChipAmtByCurrCode(GetCreditControl_HoldChipAmtByCurrCodeRt pRt) {
            GetCreditControl_HoldChipAmtByCurrCodeRp _rtn = new GetCreditControl_HoldChipAmtByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCreditControl_HoldChipAmtByCurrCode(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetChipTranRp GetChipTran(GetChipTranRt pRt) {
            GetChipTranRp _rtn = new GetChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetChipTran(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgent_UpLvlRp> GetCreditControlAgent_UpLvlAsync(GetCreditControlAgent_UpLvlRt pRt) {
            GetCreditControlAgent_UpLvlRp _rtn = new GetCreditControlAgent_UpLvlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlAgent_UpLvlAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgent_UpLvl_AgentLevelRp> GetCreditControlAgent_UpLvl_AgentLevelAsync(GetCreditControlAgent_UpLvl_AgentLevelRt pRt) {
            GetCreditControlAgent_UpLvl_AgentLevelRp _rtn = new GetCreditControlAgent_UpLvl_AgentLevelRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlAgent_UpLvl_AgentLevelAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgent_UpLvl_DtlRp> GetCreditControlAgent_UpLvl_DtlAsync(GetCreditControlAgent_UpLvl_DtlRt pRt) {
            GetCreditControlAgent_UpLvl_DtlRp _rtn = new GetCreditControlAgent_UpLvl_DtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlAgent_UpLvl_DtlAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCreditControl_CommDtlRp GetCreditControl_CommDtl(GetCreditControl_CommDtlRt pRt) {
            GetCreditControl_CommDtlRp _rtn = new GetCreditControl_CommDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCreditControl_CommDtl(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControl_CapitalTran_DtlRp> GetCreditControl_CapitalTran_DtlAsync(GetCreditControl_CapitalTran_DtlRt pRt) {
            GetCreditControl_CapitalTran_DtlRp _rtn = new GetCreditControl_CapitalTran_DtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControl_CapitalTran_DtlAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControl_ChipTran_DtlRp> GetCreditControl_ChipTran_DtlAsync(GetCreditControl_ChipTran_DtlRt pRt) {
            GetCreditControl_ChipTran_DtlRp _rtn = new GetCreditControl_ChipTran_DtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControl_ChipTran_DtlAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetMonthlyInterestRp GetMonthlyInterest(GetMonthlyInterestRt pRt) {
            GetMonthlyInterestRp _rtn = new GetMonthlyInterestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetMonthlyInterest(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMonthlyInterestRp> GetMonthlyInterestAsync(GetMonthlyInterestRt pRt) {
            GetMonthlyInterestRp _rtn = new GetMonthlyInterestRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetMonthlyInterestAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentCapitalRp GetAgentCapital(GetAgentCapitalRt pRt) {
            GetAgentCapitalRp _rtn = new GetAgentCapitalRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentCapital(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgentRollingRp> GetCreditControlAgentRollingAsync(GetCreditControlAgentRollingRt pRt) {
            GetCreditControlAgentRollingRp _rtn = new GetCreditControlAgentRollingRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlAgentRollingAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCreditControlMarkerDtlRp GetCreditControlMarkerDtl(GetCreditControlMarkerDtlRt pRt) {
            GetCreditControlMarkerDtlRp _rtn = new GetCreditControlMarkerDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCreditControlMarkerDtl(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlMarkerSummaryRp> GetCreditControlMarkerSummaryAsync(GetCreditControlMarkerSummaryRt pRt) {
            GetCreditControlMarkerSummaryRp _rtn = new GetCreditControlMarkerSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlMarkerSummaryAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCreditControlMarkerSummaryDtlRp GetCreditControlMarkerSummaryDtl(GetCreditControlMarkerSummaryDtlRt pRt) {
            GetCreditControlMarkerSummaryDtlRp _rtn = new GetCreditControlMarkerSummaryDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCreditControlMarkerSummaryDtl(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }


        public async Task<GetCreditControlMarkerReturnProportionChartRp> GetCreditControlMarkerReturnProportionChartAsync(GetCreditControlMarkerReturnProportionChartRt pRt) {
            GetCreditControlMarkerReturnProportionChartRp _rtn = new GetCreditControlMarkerReturnProportionChartRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlMarkerReturnProportionChartAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlMarkerAnalysisRp> GetCreditControlMarkerAnalysisAsync(GetCreditControlMarkerAnalysisRt pRt) {
            GetCreditControlMarkerAnalysisRp _rtn = new GetCreditControlMarkerAnalysisRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlMarkerAnalysisAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlMarkerAnalysisChartRp> GetCreditControlMarkerAnalysisChartAsync(GetCreditControlMarkerAnalysisChartRt pRt) {
            GetCreditControlMarkerAnalysisChartRp _rtn = new GetCreditControlMarkerAnalysisChartRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlMarkerAnalysisChartAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }
        public async Task<GetCreditControlMarkerReturnExpireDtlProportionChartRp> GetCreditControlMarkerReturnExpireDtlProportionChartAsync(GetCreditControlMarkerReturnExpireDtlProportionChartRt pRt) {
            GetCreditControlMarkerReturnExpireDtlProportionChartRp _rtn = new GetCreditControlMarkerReturnExpireDtlProportionChartRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlMarkerReturnExpireDtlProportionChartAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlMarkerReturnChartRp> GetCreditControlMarkerReturnChartAsync(GetCreditControlMarkerReturnChartRt pRt) {
            GetCreditControlMarkerReturnChartRp _rtn = new GetCreditControlMarkerReturnChartRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlMarkerReturnChartAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControl_AllIOUTraceRp> GetCreditControl_AllIOUTraceAsync(GetCreditControl_AllIOUTraceRt pRt) {
            GetCreditControl_AllIOUTraceRp _rtn = new GetCreditControl_AllIOUTraceRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCreditControl_AllIOUTraceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetCreditControlCustWinLossTranListRp> GetCreditControlCustWinLossTranListAsync(GetCreditControlCustWinLossTranListRt pRt) {
            GetCreditControlCustWinLossTranListRp _rtn = new GetCreditControlCustWinLossTranListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCreditControlCustWinLossTranListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetCreditControlNotice_ByAgentCodeInRp> GetCreditControlNotice_ByAgentCodeInAsync(GetCreditControlNotice_ByAgentCodeInRt pRt) {
            GetCreditControlNotice_ByAgentCodeInRp _rtn = new GetCreditControlNotice_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCreditControlNotice_ByAgentCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }
        public async Task<GetCreditControlPenaltyProblem_ByAgentCodeInRp> GetCreditControlPenaltyProblem_ByAgentCodeInAsync(GetCreditControlPenaltyProblem_ByAgentCodeInRt pRt) {
            GetCreditControlPenaltyProblem_ByAgentCodeInRp _rtn = new GetCreditControlPenaltyProblem_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCreditControlPenaltyProblem_ByAgentCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }
        public async Task<GetCreditControlTmpCredit_ByAgentCodeInRp> GetCreditControlTmpCredit_ByAgentCodeInAsync(GetCreditControlTmpCredit_ByAgentCodeInRt pRt) {
            GetCreditControlTmpCredit_ByAgentCodeInRp _rtn = new GetCreditControlTmpCredit_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCreditControlTmpCredit_ByAgentCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetCreditControlNotice_ByRowIDRp> GetCreditControlNotice_ByRowIDAsync(GetByRowIdRt pRt) {
            GetCreditControlNotice_ByRowIDRp _rtn = new GetCreditControlNotice_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlNotice_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlPenaltyProblem_ByRowIDRp> GetCreditControlPenaltyProblem_ByRowIDAsync(GetByRowIdRt pRt) {
            GetCreditControlPenaltyProblem_ByRowIDRp _rtn = new GetCreditControlPenaltyProblem_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlPenaltyProblem_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlTmpCredit_ByRowIDRp> GetCreditControlTmpCredit_ByRowIDAsync(GetByRowIdRt pRt) {
            GetCreditControlTmpCredit_ByRowIDRp _rtn = new GetCreditControlTmpCredit_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlTmpCredit_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCreditControlNotice_ByAgentCodeInRp GetCreditControlNotice_ByAgentCodeIn(GetCreditControlNotice_ByAgentCodeInRt pRt) {
            GetCreditControlNotice_ByAgentCodeInRp _rtn = new GetCreditControlNotice_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCreditControlNotice_ByAgentCodeIn(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCreditControlPenaltyProblem_ByAgentCodeInRp GetCreditControlPenaltyProblem_ByAgentCodeIn(GetCreditControlPenaltyProblem_ByAgentCodeInRt pRt) {
            GetCreditControlPenaltyProblem_ByAgentCodeInRp _rtn = new GetCreditControlPenaltyProblem_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCreditControlPenaltyProblem_ByAgentCodeIn(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlNoticeDataRp> GetCreditControlNoticeDataAsync(GetCreditControlNoticeDataRt pRt) {
            GetCreditControlNoticeDataRp _rtn = new GetCreditControlNoticeDataRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlNoticeDataAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlLabelDisplay_ByAgentCodeInRp> GetCreditControlLabelDisplay_ByAgentCodeInAsync(GetCreditControlLabelDisplay_ByAgentCodeInRt pRt) {
            GetCreditControlLabelDisplay_ByAgentCodeInRp _rtn = new GetCreditControlLabelDisplay_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlLabelDisplay_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCurrListByDateRp GetCurrListByDate() {
            GetCurrListByDateRp _rtn = new GetCurrListByDateRp();
            using (var _client = CreateClient()) {
                try {
                    // pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCurrListByDate();
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCreditControlMarkerSumRp GetCreditControlMarkerSum() {
            GetCreditControlMarkerSumRp _rtn = new GetCreditControlMarkerSumRp();
            using (var _client = CreateClient()) {
                try {
                    // pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCreditControlMarkerSum();
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlRollingChartRp> GetCreditControlRollingChartAsync(GetCreditControlRollingChartRt pRt) {
            GetCreditControlRollingChartRp _rtn = new GetCreditControlRollingChartRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlRollingChartAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }
        public async Task<GetCreditControlAppointmentAnalysisRp> GetCreditControlAppointmentAnalysisAsync(GetCreditControlAppointmentAnalysisRt pRt) {
            GetCreditControlAppointmentAnalysisRp _rtn = new GetCreditControlAppointmentAnalysisRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlAppointmentAnalysisAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }
        public async Task<GetCreditControlAppointmentAnalysisListRp> GetCreditControlAppointmentAnalysisListAsync(GetCreditControlAppointmentAnalysisListRt pRt) {
            GetCreditControlAppointmentAnalysisListRp _rtn = new GetCreditControlAppointmentAnalysisListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlAppointmentAnalysisListAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }
        public async Task<GetCreditControlContactChartRp> GetCreditControlContactChartAsync(GetCreditControlContactChartRt pRt) {
            GetCreditControlContactChartRp _rtn = new GetCreditControlContactChartRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlContactChartAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }
        public async Task<GetCreditControlContactNoContactLstRp> GetCreditControlContactNoContactLstAsync(GetCreditControlContactNoContactLstRt pRt) {
            GetCreditControlContactNoContactLstRp _rtn = new GetCreditControlContactNoContactLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlContactNoContactLstAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCreditControl_MthInterestByCompRp GetCreditControl_MthInterestByComp(GetCreditControl_MthInterestByCompRt GetCreditControl_MthInterestByCompRt) {
            GetCreditControl_MthInterestByCompRp _rtn = new GetCreditControl_MthInterestByCompRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControl_MthInterestByComp(GetCreditControl_MthInterestByCompRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCreditControl_AgentSummaryRp GetCreditControl_AgentSummary(GetCreditControl_AgentSummaryRt GetCreditControl_AgentSummaryRt) {
            GetCreditControl_AgentSummaryRp _rtn = new GetCreditControl_AgentSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControl_AgentSummary(GetCreditControl_AgentSummaryRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCreditControlCapitalRp GetCreditControlCapital(GetCreditControlCapitalRt pRt) {
            GetCreditControlCapitalRp _rtn = new GetCreditControlCapitalRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControlCapital(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCapitalTranDtl_ByCompRp GetCapitalTranDtl_ByComp(GetCapitalTranDtl_ByCompRt pRt) {
            GetCapitalTranDtl_ByCompRp _rtn = new GetCapitalTranDtl_ByCompRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCapitalTranDtl_ByComp(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlOverCreditMarkerRp> GetCreditControlOverCreditMarkerAsync(GetCreditControlOverCreditMarkerRt pRt) {
            GetCreditControlOverCreditMarkerRp _rtn = new GetCreditControlOverCreditMarkerRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCreditControlOverCreditMarkerAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetCreditControlMaxCreditMarkerRp> GetCreditControlMaxCreditMarkerAsync(GetCreditControlMaxCreditMarkerRt pRt) {
            GetCreditControlMaxCreditMarkerRp _rtn = new GetCreditControlMaxCreditMarkerRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCreditControlMaxCreditMarkerAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        //public GetAgentCredit_AgentCodeInRp GetAgentCredit_AgentCodeIn(GetAgentCredit_AgentCodeInRt pRt) {
        //    GetAgentCredit_AgentCodeInRp _rtn = new GetAgentCredit_AgentCodeInRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            pRt.pLineGrp = LoginInfo.wLineGrp;
        //            _rtn = _client.GetAgentCredit_AgentCodeIn(pRt);
        //        } catch (Exception) {
        //            throw;
        //        }
        //    }
        //    return _rtn;
        //}

        public async Task<GetAgentCredit_AgentCodeInRp> GetAgentCredit_AgentCodeIn(GetAgentCredit_AgentCodeInRt pRt) {
            GetAgentCredit_AgentCodeInRp _rtn = new GetAgentCredit_AgentCodeInRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCredit_AgentCodeInAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        //Set
        public async Task<SetCreditControlContactRp> SetCreditControlContactAsync(SetCreditControlContactRt pSetCreditControlContactRt) {
            SetCreditControlContactRp _rtn = new SetCreditControlContactRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCreditControlContactAsync(pSetCreditControlContactRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetCreditControlDocRp> SetCreditControlDocAsync(SetCreditControlDocRt pSetCreditControlDocRt) {
            SetCreditControlDocRp _rtn = new SetCreditControlDocRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCreditControlDocAsync(pSetCreditControlDocRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<SetCreditControlBookmarkRp> SetCreditControlBookmarkAsync(SetCreditControlBookmarkRt pSetCreditControlBookmarkRt) {
            SetCreditControlBookmarkRp _rtn = new SetCreditControlBookmarkRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCreditControlBookmarkAsync(pSetCreditControlBookmarkRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetCreditControlAssessRp SetCreditControlAssess(SetCreditControlAssessRt pLst) {
            SetCreditControlAssessRp _rtn = new SetCreditControlAssessRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCreditControlAssess(pLst);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetCreditControlNoticeRp SetCreditControlNotice(SetCreditControlNoticeRt pLst) {
            SetCreditControlNoticeRp _rtn = new SetCreditControlNoticeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCreditControlNotice(pLst);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetCreditControlPenaltyProblemRp SetCreditControlPenaltyProblem(SetCreditControlPenaltyProblemRt pLst) {
            SetCreditControlPenaltyProblemRp _rtn = new SetCreditControlPenaltyProblemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCreditControlPenaltyProblem(pLst);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetCreditControlTmpCreditRp SetCreditControlTmpCredit(SetCreditControlTmpCreditRt pLst) {
            SetCreditControlTmpCreditRp _rtn = new SetCreditControlTmpCreditRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCreditControlTmpCredit(pLst);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCreditControlFilterSetRp GetCreditControlFilterSet(GetCreditControlFilterSetRt pRt) {
            GetCreditControlFilterSetRp _rtn = new GetCreditControlFilterSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControlFilterSet(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAgentListByFilterSetRp> GetCreditControlAgentListByFilterSet(GetCreditControlAgentListByFilterSetRt pRt) {
            GetCreditControlAgentListByFilterSetRp _rtn = new GetCreditControlAgentListByFilterSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentListByFilterSetAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCreditControlCreditSumRp GetCreditControlCreditSum(GetCreditControlCreditSumRt pRt) {
            GetCreditControlCreditSumRp _rtn = new GetCreditControlCreditSumRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCreditControlCreditSum(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_MthInterestByCompRp GetAgentSummary_MthInterestByComp(GetAgentSummary_MthInterestByCompRt pRt) {
            GetAgentSummary_MthInterestByCompRp _rtn = new GetAgentSummary_MthInterestByCompRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentSummary_MthInterestByComp(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentCredit_AgentSummaryRp GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt) {
            GetAgentCredit_AgentSummaryRp _rtn = new GetAgentCredit_AgentSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentCredit_AgentSummary(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentFollowGroupDetailRp> GetAgentFollowGroupDetail(string pAgentCodeIn) {
            GetAgentFollowGroupDetailRp _rtn = new GetAgentFollowGroupDetailRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentFollowGroupDetailAsync(new GetByAgentCodeIn() { pAgentCodeIn = pAgentCodeIn });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<GetAgentSummary_CapitalTran_DtlRp> GetAgentSummary_CapitalTran_DtlAsync(GetAgentSummary_CapitalTran_DtlRt pRt) {
            GetAgentSummary_CapitalTran_DtlRp _rtn = new GetAgentSummary_CapitalTran_DtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetAgentSummary_CapitalTran_DtlAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }
        public GetAgentSummary_BAmountByCurrCodeRp GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt) {
            GetAgentSummary_BAmountByCurrCodeRp _rtn = new GetAgentSummary_BAmountByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummary_BAmountByCurrCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_HoldChipAmtByCurrCodeRp GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt) {
            GetAgentSummary_HoldChipAmtByCurrCodeRp _rtn = new GetAgentSummary_HoldChipAmtByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummary_HoldChipAmtByCurrCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDocumentByRefRidRp> GetDocumentByRefRid(GetDocumentByRefRidRt pRt) {
            GetDocumentByRefRidRp _rtn = new GetDocumentByRefRidRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByRefRidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCreditControlAppointmentRp> GetCreditControlAppointmentAsync(GetCreditControlAppointmentRt pRt) {
            GetCreditControlAppointmentRp _rtn = new GetCreditControlAppointmentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlAppointmentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetCreditControlAppointmentRp SetCreditControlAppointment(SetCreditControlAppointmentRt pLst) {
            SetCreditControlAppointmentRp _rtn = new SetCreditControlAppointmentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCreditControlAppointment(pLst);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlAppointment_ByRowIDRp> GetCreditControlAppointment_ByRowIDAsync(GetByRowIdRt pRowID) {
            GetCreditControlAppointment_ByRowIDRp _rtn = new GetCreditControlAppointment_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAppointment_ByRowIDAsync(pRowID);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetLyncsonReportRp> GetLyncsonReport(GetLyncsonReportRt pRt) {
            GetLyncsonReportRp _rtn = new GetLyncsonReportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetLyncsonReportAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetLyncsonReportLstRp> GetLyncsonReportLst(GetLyncsonReportLstRt pRt) {
            GetLyncsonReportLstRp _rtn = new GetLyncsonReportLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetLyncsonReportLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetLyncsonReportRp> SetLyncsonReport(SetLyncsonReportRt pSetLyncsonReportRt) {
            SetLyncsonReportRp _rtn = new SetLyncsonReportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetLyncsonReportAsync(pSetLyncsonReportRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<ActionLyncsonReportRp> ActionLyncsonReport(ActionLyncsonReportRt pActionLyncsonReportRt) {
            ActionLyncsonReportRp _rtn = new ActionLyncsonReportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.ActionLyncsonReportAsync(pActionLyncsonReportRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBFTranOutstanding_ByAgentCodeInRp> GetBFTranOutstanding_ByAgentCodeInAsync(GetBFTranOutstanding_ByAgentCodeInRt pRt) {
            GetBFTranOutstanding_ByAgentCodeInRp _rtn = new GetBFTranOutstanding_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBFTranOutstanding_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentFollowRp GetAgentFollow(GetAgentFollowRt pRt) {
            GetAgentFollowRp _rtn = new GetAgentFollowRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetAgentFollow(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }
        public GetCreditControlAgentFollowRp GetCreditControlAgentFollow(GetCreditControlAgentFollowRt pRt) {
            GetCreditControlAgentFollowRp _rtn = new GetCreditControlAgentFollowRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetCreditControlAgentFollow(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetTeamMemberList_CreditControlRp GetTeamMemberList_CreditControl(GetTeamMemberList_CreditControlRt pRt) {
            GetTeamMemberList_CreditControlRp _rtn = new GetTeamMemberList_CreditControlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetTeamMemberList_CreditControl(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }



        public async Task<GetAgentFollowRp> GetAgentFollowAsync(GetAgentFollowRt pRt) {
            GetAgentFollowRp _rtn = new GetAgentFollowRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentFollowAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCreditControlAgentFollowRp> GetCreditControlAgentFollowAsync(GetCreditControlAgentFollowRt pRt) {
            GetCreditControlAgentFollowRp _rtn = new GetCreditControlAgentFollowRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCreditControlAgentFollowAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentFollowDtl_ByAgentCodeInRp> GetAgentFollowDtl_ByAgentCodeInAsync(GetAgentFollowDtl_ByAgentCodeInRt pRt) {
            GetAgentFollowDtl_ByAgentCodeInRp _rtn = new GetAgentFollowDtl_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentFollowDtl_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCreditControlAgentFollowDtl_ByAgentCodeInRp> GetCreditControlAgentFollowDtl_ByAgentCodeInAsync(GetCreditControlAgentFollowDtl_ByAgentCodeInRt pRt) {
            GetCreditControlAgentFollowDtl_ByAgentCodeInRp _rtn = new GetCreditControlAgentFollowDtl_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditControlAgentFollowDtl_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }
    }
}
