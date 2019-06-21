using RollsMary.Data.RequestModels.Operate;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Operate;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface IOperateService {
        //Operate
        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranDtlLst")]
        //GetOperateTranDtlLstRp GetOperateTranDtlLst(GetOperateTranDtlRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranDtl")]
        //GetOperateTranRp GetOperateTranDtl(GetOperateTranDtlRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranCompLst")]
        //GetOperateTranCompLstRp GetOperateTranCompLst(GetOperateTranCompRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompLstByFilters")]
        //GetOperateCompByFiltersRp GetOperateCompLstByFilters(GetOperateCompByFiltersRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompCreditList")]
        //GetOperateCompCreditLstRp GetOperateCompCreditList(OperateCompCreditRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateGameSiteLst")]
        //GetOperateGameSiteLstRp GetOperateGameSiteLst();

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/ActionOperate")]
        //ActionOperateRp ActionOperate(ActionOperateRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CheckOperateStatusBeforeSettle")]
        //CheckOperateStatusBeforeSettleRp CheckOperateStatusBeforeSettle(CheckOperateStatusBeforeSettleRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/ActionGameSettle")]
        //ActionGameSettleRp ActionGameSettle(ActionGameSettleRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/ActionOperateTranDtlPhotoInsert")]
        //ActionOperateTranDtlPhotoRp ActionOperateTranDtlPhotoInsert(ActionOperateTranDtlPhotoRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/ActionOperateTranDtlPhotoDelete")]
        //ActionOperateTranDtlPhotoRp ActionOperateTranDtlPhotoDelete(ActionOperateTranDtlPhotoRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranSettleLst")]
        //GetOperateTranSettleLstRp GetOperateTranSettleLst(GetOperateTranSettleRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateTranDtlPhotoLst")]
        //GetOperateTranDtlPhotoRp GetOperateTranDtlPhotoLst(GetOperateTranDtlPhotoRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateAgentCustomerLst")]
        //GetOperateAgentCustomerRp GetOperateAgentCustomerLst(GetOperateAgentCustomerRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompDtl")]
        //GetOperateCompDtlRp GetOperateCompDtl(OperateCompRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CreateUpdOperateComp")]
        //NewRowRp CreateUpdOperateComp(CreateOperateCompRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CreateOperateCompCredit")]
        //NewRowRp CreateOperateCompCredit(CreateOperateCompCreditRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompCreditByRowID")]
        //GetOperateCompCreditRp GetOperateCompCreditByRowID(GetOperateCompCreditRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CreateUpdOperateCompDtl")]
        //NewRowRp CreateUpdOperateCompDtl(CreateOperateCompDtlRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateComp")]
        //GetOperateCompRp GetOperateComp(OperateCompRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateSMSRt")]
        //GetOperateSMSLstRp GetOperateSMSLst(GetOperateSMSRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompLst")]
        //GetOperateCompLstRp GetOperateCompLst(GetOperateCompLstRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompDtl")]
        //GetOperateCompDtlRp GetOperateCompDtl(GetOperateCompDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompLst")]
        GetOperateCompLstRp GetOperateCompLst(GetOperateCompLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompDtl")]
        GetOperateCompDtlRp GetOperateCompDtl(GetOperateCompDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateComp")]
        SetOperateCompRp SetOperateComp(SetOperateCompRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompDtlByAgentCodeIn")]
        GetOperateCompDtlRp GetOperateCompDtlByAgentCodeIn(GetOperateCompDtlRt pRt);
    
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateCompDtl")]
        ResponseModels.OnlyMsgRp SetOperateCompDtl(SetOperateCompDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateCompCredit")]
        ResponseModels.OnlyMsgRp SetOperateCompCredit(SetOperateCompCreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetOperateCompCredit")]
        GetOperateCompCreditRp GetOperateCompCredit(GetOperateCompCreditRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOperateSMS")]
        //GetOperateSMSRp GetOperateSMS(GetOperateSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOperateTranSMS")]
        ResponseModels.OnlyMsgRp SetOperateTranSMS(SetOperateTranSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenOperateDailySMS")]
        ResponseModels.OnlyMsgRp GenOperateDailySMS(GenOperateDailySMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessSMS")]
        ResponseModels.OnlyMsgRp SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt);

        //營運Db Join Rollsmary table相關的Function
        //營運相關的Table放到Rollsmary_Operate，有部分需要訪問Rollsmary的部分寫到以下(Left Join/Inner Join)

     

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/Op_GetValue_GetOpUsr_ByKeyList")]
        //Op_GetValue_GetOpUsr_ByKeyListRp Op_GetValue_GetOpUsr_ByKeyList(Op_GetValue_GetOpUsr_ByKeyListRt pRt, ref string _msg);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOpValue_OperateTranInOrUp_ByKeyList")]
        //GetOpValue_OperateTranInOrUp_ByKeyListRp GetOpValue_OperateTranInOrUp_ByKeyList(GetOp_ByTableCodeKeyListRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetOpValue_EOperateSettleProcess_ByKeyList")]
        //GetOpValue_EOperateSettleProcess_ByKeyListRp GetOpValue_EOperateSettleProcess_ByKeyList(GetOp_ByTableCodeKeyListRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/SetOpExt_EOperateTranInsertUpdate")]
        //ResponseModels.OnlyMsgRp SetOpExt_EOperateTranInsertUpdate(SetOpExt_EOperateTranInsertUpdateRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/SetOpExt_EOperateSettleProcess")]
        //ResponseModels.OnlyMsgRp SetOpExt_EOperateSettleProcess(SetOpExt_EOperateSettleProcessRt pRt);
    }
}