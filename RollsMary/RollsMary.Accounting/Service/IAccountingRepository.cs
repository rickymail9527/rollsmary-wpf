using RollsMary.Accounting.AccountingService;
using System.Threading.Tasks;

namespace RollsMary.Accounting.Service {
    public interface IAccountingRepository {
        Task<GetGlDeptListRp> GetGlDeptListAsync(GetGlDeptListRt pRt);
        Task<GetGlDept_ByRowIDRp> GetGlDept_ByRowIDAsync(GetByRowIdRt pRt);
        Task<SetBaseRp> SetGlDept(SetGlDeptRt pRt);        
        Task<GetCOAOptionsRp> GetCOAOptions(GetCOAOptionsRt pRt);
        Task<GetVouDtlEventCodeRp> GetVouDtlEventCode(GetVouDtlEventCodeRt pRt);
        Task<GetVouDtlRp> GetVouDtl(GetVouDtlRt pRt);
        Task<GetVouDtlListRp> GetVouDtlList(GetVouDtlListRt pRt);
        Task<GetVouListRp> GetVouList(GetVouListRt pRt);
        GetCOAOptionsRp GetSyncCOAOptions(GetCOAOptionsRt pRt);
        GetVouPrefixListRp GetSyncVouPrefixList();
        GetGlDeptListRp GetSyncGlDeptList(GetGlDeptListRt pRt);
        GetUniqueIDRp GetUniqueID(GetUniqueIDRt pRt);
        Task<GetGlVou_ByRowIDRp> GetGlVou_ByRowID(GetByRowIdRt pRt);
        Task<GetGlVouDtl_ByVouIDRp> GetGlVouDtl_ByVouID(GetGlVouDtl_ByVouIDRt pRt);
        Task<OnlyMsgRp> GlVouCUD(GlVouCUDRt pRt);
        Task<OnlyMsgRp> SetVoucherReviewStatus(SetVoucherReviewStatusRt pRt);
        Task<GetLatestCurrentRp> GetLatestCurrent(GetLatestCurrentRt pRt);
        Task<GetRoleProgDtlListRp> GetRoleProgDtlList(GetRoleProgDtlListRt pRt);
        Task<GenAccessTokenRp> GenAccessToken(string pRt);
        Task<GetExcelExportRp> GetExcelExport(string pToken);
        Task<GetGlVouImageListRp> GetGlVouImageList(GetGlVouImageListRt rt);
        Task<OnlyMsgRp> SetGlVouImage(SetGlVouImageRt rt);
        GetSysPeriodListRp GetSysPeriodList();
        GetFxMasterLstRp GetFxMasterLst();
        Task<GetGlCoaLstRp> GetGlCoaLst(GetGlCoaLstRt pRt);
        Task<SetBaseRp> SetGlCoa(System.Collections.Generic.List<GetGlCoaLstResult> pGlCoaData);
        GetNormalFxMasterRp GetNormalFxMaster();
        Task<GetFxRateListRp> GetFxRateList(GetFxRateListRt pRt);

        Task<GetFxRate_ByRowIDRp> GetFxRate_ByRowID(GetByRowIdRt pRt);
        Task<OnlyMsgRp> SetFxRate(System.Collections.Generic.List<GetFxRate_ByRowIDResult> pGlCoaData,char? pActionType);
        Task<GetCompExpShareListRp> GetCompExpShareList(GetCompExpShareListRt pRt);
        Task<GetCompExpShare_ByRowIDRp> GetCompExpShare_ByRowIDAsync(GetByRowIdRt pRt);
        Task<GetCompExpGrpRp> GetCompExpGrp();
        Task<OnlyMsgRp> SetCompExpShare(System.Collections.Generic.List<GetCompExpShare_ByRowIDResult> pGlCoaData, char? pActionType);
        GetAccountingMiscItemRp GetAccountingMiscItem(GetAccountingMiscItemRt pRt);
        Task<GetAccountingMiscItemRp> GetAccountingMiscItemAsync(GetAccountingMiscItemRt pRt);
        Task<GetAccountingMiscLstRp> GetAccountingMiscLstAsync(GetAccountingMiscLstRt pRt);
        Task<GetAccountingMiscLstByGrpRp> GetAccountingMiscLstByGrpAsync(GetAccountingMiscLstByGrpRt pRt);
        GetAccountingMiscLstByGrpRp GetAccountingMiscLstByGrp(GetAccountingMiscLstByGrpRt pRt);
        GetAccountingMiscLstRp GetAccountingMiscLst(GetAccountingMiscLstRt pRt);
        GetAccountingMiscRp GetAccountingMisc(GetAccountingMiscRt pRt);
        Task<GetAccountingMiscRp> GetAccountingMiscAsync(GetAccountingMiscRt pRt);
        SetAccountingMiscRp SetAccountingMisc(SetAccountingMiscRt pRt);
        GetAccountingIncomeItemRp GetAccountingIncomeItem(GetAccountingIncomeItemRt pRt);
        Task<GetAccountingIncomeItemRp> GetAccountingIncomeItemAsync(GetAccountingIncomeItemRt pRt);
        Task<GetAccountingIncomeLstRp> GetAccountingIncomeLstAsync(GetAccountingIncomeLstRt pRt);
        Task<GetAccountingIncomeLstByGrpRp> GetAccountingIncomeLstByGrpAsync(GetAccountingIncomeLstByGrpRt pRt);
        GetAccountingIncomeLstByGrpRp GetAccountingIncomeLstByGrp(GetAccountingIncomeLstByGrpRt pRt);
        GetAccountingIncomeLstRp GetAccountingIncomeLst(GetAccountingIncomeLstRt pRt);
        GetAccountingIncomeRp GetAccountingIncome(GetAccountingIncomeRt pRt);
        Task<GetAccountingIncomeRp> GetAccountingIncomeAsync(GetAccountingIncomeRt pRt);
        SetAccountingIncomeRp SetAccountingIncome(SetAccountingIncomeRt pRt);
        Task<GetAccountingConditionLstRp> GetAccountingConditionLstAsync(GetAccountingConditionLstRt pRt);
        GetAccountingConditionRp GetAccountingCondition(GetAccountingConditionRt pRt);
        SetAccountingConditionRp SetAccountingCondition(SetAccountingConditionRt pRt);
        Task<GetAccountingAgentShareRp> GetAccountingAgentShareAsync(GetAccountingAgentShareRt pRt);
    }
}

