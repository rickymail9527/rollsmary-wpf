using RollsMary.Data.RequestModels.EMI;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.EMI;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IEMIService" in both code and config file together.
    [ServiceContract]
    public interface IEMIService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrCapitalTran")]
        GetUsrCapitalTranRp GetUsrCapitalTran(GetUsrCapitalTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_Store_RefNo")]
        GetCapitalTran_Store_RefNoRp GetCapitalTran_Store_RefNo(GetCapitalTran_Store_RefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrCapitalTran_Store_RefNo")]
        GetUsrCapitalTran_Store_RefNoRp GetUsrCapitalTran_Store_RefNo(GetUsrCapitalTran_Store_RefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUsrCapital")]
        SetUsrCapitalRp SetUsrCapital(SetUsrCapitalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrChipTran")]
        GetUsrChipTranRp GetUsrChipTran(GetUsrChipTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrChipTran_RefNo")]
        GetUsrChipTran_RefNoRp GetUsrChipTran_RefNo(GetUsrChipTran_RefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUsrChipTranWithdraw")]
        SetUsrChipTranWithdrawRp SetUsrChipTranWithdraw(SetUsrChipTranWithdrawRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUsrChipTran")]
        SetUsrChipTranRp SetUsrChipTran(SetUsrChipTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUsrChipTranEdit")]
        SetUsrChipTranEditRp SetUsrChipTranEdit(SetUsrChipTranEditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrDepositWithdrawRequest")]
        GetUsrDepositWithdrawRequestRp GetUsrDepositWithdrawRequest(GetUsrDepositWithdrawRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUsrDepositWithdrawRequest")]
        SetUsrDepositWithdrawRequestRp SetUsrDepositWithdrawRequest(SetUsrDepositWithdrawRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrDepositWithdrawRequest_ByRowID")]
        GetUsrDepositWithdrawRequest_ByRowIDRp GetUsrDepositWithdrawRequest_ByRowID(GetUsrDepositWithdrawRequest_ByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrChipCapitalBal")]
        GetUsrChipCapitalBalRp GetUsrChipCapitalBal(GetUsrChipCapitalBalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);
    }
}