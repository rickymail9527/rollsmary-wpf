using RollsMary.Data.RequestModels.Accounting;
using RollsMary.Share.Models;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Accounting;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {
    [ServiceContract]
    public interface IAccountingService {
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGlDeptList")]
        GetGlDeptListRp GetGlDeptList(GetGlDeptListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGlDept_ByRowID")]
        GetGlDept_ByRowIDRp GetGlDept_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGlDept")]
        ResponseModels.SetBaseRp SetGlDept(SetGlDeptRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGlCoaLst")]
        GetGlCoaLstRp GetGlCoaLst(GetGlCoaLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGlCoa")]
        ResponseModels.SetBaseRp SetGlCoa(SetGlCoaRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCOAOptions")]
        GetCOAOptionsRp GetCOAOptions(GetCOAOptionsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVouDtlEventCode")]
        GetVouDtlEventCodeRp GetVouDtlEventCode(GetVouDtlEventCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVouDtl")]
        GetVouDtlRp GetVouDtl(GetVouDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVouDtlList")]
        GetVouDtlListRp GetVouDtlList(GetVouDtlListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVouList")]
        GetVouListRp GetVouList(GetVouListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVouPrefixList")]
        GetVouPrefixListRp GetVouPrefixList();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUniqueID")]
        GetUniqueIDRp GetUniqueID(GetUniqueIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGlVou_ByRowID")]
        GetGlVou_ByRowIDRp GetGlVou_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGlVouDtl_ByVouID")]
        GetGlVouDtl_ByVouIDRp GetGlVouDtl_ByVouID(GetGlVouDtl_ByVouIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GlVouCUD")]
        ResponseModels.OnlyMsgRp GlVouCUD(GlVouCUDRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetVoucherReviewStatus")]
        ResponseModels.OnlyMsgRp SetVoucherReviewStatus(SetVoucherReviewStatusRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLatestCurrent")]
        GetLatestCurrentRp GetLatestCurrent(GetLatestCurrentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoleProgDtlList")]
        GetRoleProgDtlListRp GetRoleProgDtlList(GetRoleProgDtlListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGlVouImageList")]
        GetGlVouImageListRp GetGlVouImageList(GetGlVouImageListRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGlVouImage")]
        ResponseModels.OnlyMsgRp SetGlVouImage(SetGlVouImageRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSysPeriodList")]
        GetSysPeriodListRp GetSysPeriodList();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFxMasterLst")]
        GetFxMasterLstRp GetFxMasterLst();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetNormalFxMaster")]
        GetNormalFxMasterRp GetNormalFxMaster();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFxRateList")]
        GetFxRateListRp GetFxRateList(GetFxRateListRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFxRate_ByRowID")]
        GetFxRate_ByRowIDRp GetFxRate_ByRowID(Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetFxRate")]
        ResponseModels.OnlyMsgRp SetFxRate(SetFxRateRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompExpGrp")]
        GetCompExpGrpRp GetCompExpGrp();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompExpShareList")]
        GetCompExpShareListRp GetCompExpShareList(GetCompExpShareListRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompExpShare_ByRowID")]
        GetCompExpShare_ByRowIDRp GetCompExpShare_ByRowID(Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCompExpShare")]
        ResponseModels.OnlyMsgRp SetCompExpShare(SetCompExpShareRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingMiscItem")]
        GetAccountingMiscItemRp GetAccountingMiscItem(GetAccountingMiscItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingMiscLst")]
        GetAccountingMiscLstRp GetAccountingMiscLst(GetAccountingMiscLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingMiscLstByGrp")]
        GetAccountingMiscLstByGrpRp GetAccountingMiscLstByGrp(GetAccountingMiscLstByGrpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingMisc")]
        GetAccountingMiscRp GetAccountingMisc(GetAccountingMiscRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAccountingMisc")]
        SetAccountingMiscRp SetAccountingMisc(SetAccountingMiscRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingIncomeItem")]
        GetAccountingIncomeItemRp GetAccountingIncomeItem(GetAccountingIncomeItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingIncomeLst")]
        GetAccountingIncomeLstRp GetAccountingIncomeLst(GetAccountingIncomeLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingIncomeLstByGrp")]
        GetAccountingIncomeLstByGrpRp GetAccountingIncomeLstByGrp(GetAccountingIncomeLstByGrpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingIncome")]
        GetAccountingIncomeRp GetAccountingIncome(GetAccountingIncomeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAccountingIncome")]
        SetAccountingIncomeRp SetAccountingIncome(SetAccountingIncomeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingConditionLst")]
        GetAccountingConditionLstRp GetAccountingConditionLst(GetAccountingConditionLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingCondition")]
        GetAccountingConditionRp GetAccountingCondition(GetAccountingConditionRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAccountingCondition")]
        SetAccountingConditionRp SetAccountingCondition(SetAccountingConditionRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountingAgentShare")]
        GetAccountingAgentShareRp GetAccountingAgentShare(GetAccountingAgentShareRt pRt);
    }
}
