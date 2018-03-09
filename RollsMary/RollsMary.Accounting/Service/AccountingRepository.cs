using RollsMary.Accounting.AccountingService;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.ServiceModel;
using System.Threading.Tasks;

namespace RollsMary.Accounting.Service {
    public class AccountingRepository : IAccountingRepository {
        private AccountingServiceClient CreateClient() {
            WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            _certBaseBinding.Security.Message.EstablishSecurityContext = false;
            AccountingServiceClient _client = new AccountingServiceClient(_certBaseBinding, ConnectionSet.AccountingEndpointAddress);
            Acs.Gz.ServiceModel.Proxy<AccountingService.IAccountingService>.Configure(_client);
            return _client;
        }
        public async Task<GetGlDeptListRp> GetGlDeptListAsync(GetGlDeptListRt pRt) {
            GetGlDeptListRp _rtn = new GetGlDeptListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetGlDeptListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCOAOptionsRp> GetCOAOptions(GetCOAOptionsRt pRt) {
            GetCOAOptionsRp _rtn = new GetCOAOptionsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCOAOptionsAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetVouDtlEventCodeRp> GetVouDtlEventCode(GetVouDtlEventCodeRt pRt) {
            GetVouDtlEventCodeRp _rtn = new GetVouDtlEventCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVouDtlEventCodeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetVouDtlRp> GetVouDtl(GetVouDtlRt pRt) {
            GetVouDtlRp _rtn = new GetVouDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVouDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetVouListRp> GetVouList(GetVouListRt pRt) {
            GetVouListRp _rtn = new GetVouListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVouListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCOAOptionsRp GetSyncCOAOptions(GetCOAOptionsRt pRt) {
            GetCOAOptionsRp _rtn = new GetCOAOptionsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCOAOptions(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetVouPrefixListRp GetSyncVouPrefixList() {
            GetVouPrefixListRp _rtn = new GetVouPrefixListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetVouPrefixList();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetGlDeptListRp GetSyncGlDeptList(GetGlDeptListRt pRt) {
            GetGlDeptListRp _rtn = new GetGlDeptListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetGlDeptList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetUniqueIDRp GetUniqueID(GetUniqueIDRt pRt) {
            GetUniqueIDRp _rtn = new GetUniqueIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUniqueID(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetGlVou_ByRowIDRp> GetGlVou_ByRowID(GetByRowIdRt pRt) {
            GetGlVou_ByRowIDRp _rtn = new GetGlVou_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGlVou_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetGlVouDtl_ByVouIDRp> GetGlVouDtl_ByVouID(GetGlVouDtl_ByVouIDRt pRt) {
            GetGlVouDtl_ByVouIDRp _rtn = new GetGlVouDtl_ByVouIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGlVouDtl_ByVouIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<OnlyMsgRp> GlVouCUD(GlVouCUDRt pRt) {
            OnlyMsgRp _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GlVouCUDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<OnlyMsgRp> SetVoucherReviewStatus(SetVoucherReviewStatusRt pRt) {
            OnlyMsgRp _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetVoucherReviewStatusAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetLatestCurrentRp> GetLatestCurrent(GetLatestCurrentRt pRt) {
            GetLatestCurrentRp _rtn = new GetLatestCurrentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetLatestCurrentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRoleProgDtlListRp> GetRoleProgDtlList(GetRoleProgDtlListRt pRt) {
            GetRoleProgDtlListRp _rtn = new GetRoleProgDtlListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRoleProgDtlListAsync(pRt);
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

        public async Task<GetGlVouImageListRp> GetGlVouImageList(GetGlVouImageListRt pRt) {
            GetGlVouImageListRp _rtn = new GetGlVouImageListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGlVouImageListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<OnlyMsgRp> SetGlVouImage(SetGlVouImageRt pRt) {
            OnlyMsgRp _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetGlVouImageAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetSysPeriodListRp GetSysPeriodList() {
            GetSysPeriodListRp _rtn = new GetSysPeriodListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSysPeriodList();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetFxMasterLstRp GetFxMasterLst() {
            GetFxMasterLstRp _rtn = new GetFxMasterLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetFxMasterLst();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetGlCoaLstRp> GetGlCoaLst(GetGlCoaLstRt pRt) {
            GetGlCoaLstRp _rtn = new GetGlCoaLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGlCoaLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetGlCoa(System.Collections.Generic.List<GetGlCoaLstResult> pGlCoaData) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetGlCoaAsync(new SetGlCoaRt() { pGlCoaData = pGlCoaData.ToArray(), bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetNormalFxMasterRp GetNormalFxMaster() {
            GetNormalFxMasterRp _rtn = new GetNormalFxMasterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetNormalFxMaster();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetFxRateListRp> GetFxRateList(GetFxRateListRt pRt) {
            GetFxRateListRp _rtn = new GetFxRateListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFxRateListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetFxRate_ByRowIDRp> GetFxRate_ByRowID(GetByRowIdRt pRt) {
            GetFxRate_ByRowIDRp _rtn = new GetFxRate_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFxRate_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<OnlyMsgRp> SetFxRate(System.Collections.Generic.List<GetFxRate_ByRowIDResult> pFxData, char? actionType) {
            OnlyMsgRp _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetFxRateAsync(new SetFxRateRt() { pData = pFxData.ToArray(), bActionType = actionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetGlDept_ByRowIDRp> GetGlDept_ByRowIDAsync(GetByRowIdRt pRt) {
            GetGlDept_ByRowIDRp _rtn = new GetGlDept_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetGlDept_ByRowIDAsync(pRt);

                } catch (Exception _ex) {

                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetGlDept(SetGlDeptRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetGlDeptAsync(pRt);
                } catch (Exception _ex) {

                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompExpShareListRp> GetCompExpShareList(GetCompExpShareListRt pRt) {
            GetCompExpShareListRp _rtn = new GetCompExpShareListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompExpShareListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompExpShare_ByRowIDRp> GetCompExpShare_ByRowIDAsync(GetByRowIdRt pRt) {
            GetCompExpShare_ByRowIDRp _rtn = new GetCompExpShare_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompExpShare_ByRowIDAsync(pRt);
                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetCompExpGrpRp> GetCompExpGrp() {
            GetCompExpGrpRp _rtn = new GetCompExpGrpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompExpGrpAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<OnlyMsgRp> SetCompExpShare(List<GetCompExpShare_ByRowIDResult> compLst, char? pActionType) {
            OnlyMsgRp _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCompExpShareAsync(new SetCompExpShareRt() { pData = compLst.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetVouDtlListRp> GetVouDtlList(GetVouDtlListRt pRt) {
            GetVouDtlListRp _rtn = new GetVouDtlListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVouDtlListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAccountingMiscItemRp> GetAccountingMiscItemAsync(GetAccountingMiscItemRt pRt) {
            GetAccountingMiscItemRp _rtn = new GetAccountingMiscItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountingMiscItemAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAccountingMiscItemRp GetAccountingMiscItem(GetAccountingMiscItemRt pRt) {
            GetAccountingMiscItemRp _rtn = new GetAccountingMiscItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountingMiscItem(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetAccountingMiscLstRp> GetAccountingMiscLstAsync(GetAccountingMiscLstRt pRt) {
            GetAccountingMiscLstRp _rtn = new GetAccountingMiscLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountingMiscLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAccountingMiscLstByGrpRp> GetAccountingMiscLstByGrpAsync(GetAccountingMiscLstByGrpRt pRt) {
            GetAccountingMiscLstByGrpRp _rtn = new GetAccountingMiscLstByGrpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountingMiscLstByGrpAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAccountingMiscLstByGrpRp GetAccountingMiscLstByGrp(GetAccountingMiscLstByGrpRt pRt) {
            GetAccountingMiscLstByGrpRp _rtn = new GetAccountingMiscLstByGrpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountingMiscLstByGrp(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAccountingMiscLstRp GetAccountingMiscLst(GetAccountingMiscLstRt pRt) {
            GetAccountingMiscLstRp _rtn = new GetAccountingMiscLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountingMiscLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAccountingMiscRp GetAccountingMisc(GetAccountingMiscRt pRt) {
            GetAccountingMiscRp _rtn = new GetAccountingMiscRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountingMisc(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAccountingMiscRp> GetAccountingMiscAsync(GetAccountingMiscRt pRt) {
            GetAccountingMiscRp _rtn = new GetAccountingMiscRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountingMiscAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetAccountingMiscRp SetAccountingMisc(SetAccountingMiscRt SetAccountingMiscRt) {
            SetAccountingMiscRp _rtn = new SetAccountingMiscRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAccountingMisc(SetAccountingMiscRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAccountingIncomeItemRp> GetAccountingIncomeItemAsync(GetAccountingIncomeItemRt pRt) {
            GetAccountingIncomeItemRp _rtn = new GetAccountingIncomeItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountingIncomeItemAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetAccountingIncomeItemRp GetAccountingIncomeItem(GetAccountingIncomeItemRt pRt) {
            GetAccountingIncomeItemRp _rtn = new GetAccountingIncomeItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountingIncomeItem(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetAccountingIncomeLstRp> GetAccountingIncomeLstAsync(GetAccountingIncomeLstRt pRt) {
            GetAccountingIncomeLstRp _rtn = new GetAccountingIncomeLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountingIncomeLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAccountingIncomeLstRp GetAccountingIncomeLst(GetAccountingIncomeLstRt pRt) {
            GetAccountingIncomeLstRp _rtn = new GetAccountingIncomeLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountingIncomeLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetAccountingIncomeLstByGrpRp> GetAccountingIncomeLstByGrpAsync(GetAccountingIncomeLstByGrpRt pRt) {
            GetAccountingIncomeLstByGrpRp _rtn = new GetAccountingIncomeLstByGrpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountingIncomeLstByGrpAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAccountingIncomeLstByGrpRp GetAccountingIncomeLstByGrp(GetAccountingIncomeLstByGrpRt pRt) {
            GetAccountingIncomeLstByGrpRp _rtn = new GetAccountingIncomeLstByGrpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountingIncomeLstByGrp(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetAccountingIncomeRp GetAccountingIncome(GetAccountingIncomeRt pRt) {
            GetAccountingIncomeRp _rtn = new GetAccountingIncomeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountingIncome(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAccountingIncomeRp> GetAccountingIncomeAsync(GetAccountingIncomeRt pRt) {
            GetAccountingIncomeRp _rtn = new GetAccountingIncomeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountingIncomeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetAccountingIncomeRp SetAccountingIncome(SetAccountingIncomeRt SetAccountingIncomeRt) {
            SetAccountingIncomeRp _rtn = new SetAccountingIncomeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAccountingIncome(SetAccountingIncomeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetAccountingConditionLstRp> GetAccountingConditionLstAsync(GetAccountingConditionLstRt pRt) {
            GetAccountingConditionLstRp _rtn = new GetAccountingConditionLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountingConditionLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAccountingConditionRp GetAccountingCondition(GetAccountingConditionRt pRt) {
            GetAccountingConditionRp _rtn = new GetAccountingConditionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountingCondition(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetAccountingConditionRp SetAccountingCondition(SetAccountingConditionRt SetAccountingConditionRt) {
            SetAccountingConditionRp _rtn = new SetAccountingConditionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAccountingCondition(SetAccountingConditionRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAccountingAgentShareRp> GetAccountingAgentShareAsync(GetAccountingAgentShareRt pRt) {
            GetAccountingAgentShareRp _rtn = new GetAccountingAgentShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountingAgentShareAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

    }
}
