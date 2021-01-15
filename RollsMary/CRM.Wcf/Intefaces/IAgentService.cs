using CRM.Data.RequestModels.Agent;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.Agent;
using RollsMary.Share.Global.Constants;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace CRM.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IAgentService" in both code and config file together.
    [ServiceContract]
    public interface IAgentService {

        #region Account Relationships Analysis
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionAccountRelationshipsAnalysis")]
        ActionAccountRelationshipsAnalysisRp ActionAccountRelationshipsAnalysis(ActionAccountRelationshipsAnalysisRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDownlineSettings")]
        GetDownlineSettingsRp GetDownlineSettings(GetDownlineSettingsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountAnalysis")]
        GetAccountAnalysisRp GetAccountAnalysis(GetAccountAnalysisRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountAnalysisAgentInfo")]
        GetAccountAnalysisAgentInfoRp GetAccountAnalysisAgentInfo(GetAccountAnalysisAgentInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountAnalysisAgentRolling")]
        GetAccountAnalysisAgentRollingRp GetAccountAnalysisAgentRolling(GetAccountAnalysisAgentRollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAccountRelationshipAnalysisLst")]
        GetAccountRelationshipAnalysisLstRp GetAccountRelationshipAnalysisLst(GetAccountRelationshipAnalysisLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsers_ByDept_Agent")]
        GetUsers_ByDeptRp GetUsers_ByDept_Agent(GetUsers_ByDeptRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_ByAgentCodeInForPassenger")]
        GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt rt);
        #endregion

        #region Alteration Of Share

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAlterationOfShare")]
        GetAlterationOfShareRp GetAlterationOfShare(GetAlterationOfShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAlterationOfShare")]
        SetAlterationOfShareRp SetAlterationOfShare(SetAlterationOfShareRt pRt, ActionType type);

        #endregion

    }
}
