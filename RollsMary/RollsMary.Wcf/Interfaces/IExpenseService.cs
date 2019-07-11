using RollsMary.Data.RequestModels.Expense;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Expense;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface IExpenseService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpTranCard")]
        GetExpTranCardRp GetExpTranCard(GetExpTranCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpTranCard_ByRowId")]
        GetExpTranCard_ByRowIDRp GetExpTranCard_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetExpTranCard")]
        SetExpTranCardRp SetExpTranCard(SetExpTranCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompCageLst")]
        GetCompCageListRp GetCompCageLst(RollsMary.Data.RequestModels.GetCompCageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCard")]
        GetAgentCardRp GetAgentCard(GetAgentCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCard_ByRowId")]
        GetAgentCard_ByRowIDRp GetAgentCard_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentCard")]
        string SetAgentCard(SetAgentCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCardCreditTran")]
        GetAgentCardCreditTranRp GetAgentCardCreditTran(GetAgentCardTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCardCreditTran_ByCardCodeIn")]
        GetAgentCardCreditTran_ByCardCodeInRp GetAgentCardCreditTran_ByCardCodeIn(GetAgentCardTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentCardCreditTran")]
        string SetAgentCardCreditTran(SetAgentCardCreditTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCardCashTran")]
        GetAgentCardCashTranRp GetAgentCardCashTran(GetAgentCardTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCardCashTran_ByRowId")]
        GetAgentCardCashTran_ByRowIDRp GetAgentCardCashTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentCardCashTran")]
        string SetAgentCardCashTran(SetAgentCardCashTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTran")]
        GetBFTranRp GetBFTran(GetBFTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTran_ByRowId")]
        GetBFTran_ByRowIDRp GetBFTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTranByRowId")]
        GetBFTran_ByRowIDRp GetBFTranByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTranRtn_ByBFRID")]
        GetBFTranRtn_ByBFRIDRp GetBFTranRtn_ByBFRID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTranOutStanding")]
        GetBFTranOutStandingRp GetBFTranOutStanding(GetBFTranOutStandingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBFTran")]
        string SetBFTran(SetBFTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseManagement")]
        GetExpenseManagementRp GetExpenseManagement(RollsMary.Data.RequestModels.OnlyBaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpDefault")]
        decimal? GetExpDefault(GetExpDefaultRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetOutstandingBFExpListByAgent_Expense")]
        GetOutstandingBFExpListByAgent_ExpenseRp GetOutstandingBFExpListByAgent_Expense(GetOutstandingBFExpListByAgent_ExpenseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCardApplication")]
        GetAgentCardApplicationRp GetAgentCardApplication(GetAgentCardApplicationRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCardApplication_ByRowId")]
        GetAgentCardApplication_ByRowIDRp GetAgentCardApplication_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentCardApplication")]
        string SetAgentCardApplication(SetAgentCardApplicationRt pRt);
    }
}