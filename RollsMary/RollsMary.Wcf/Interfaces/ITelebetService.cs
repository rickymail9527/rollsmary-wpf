using RollsMary.Data.RequestModels.Telebet;
using RollsMary.Share.Models;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Telebet;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface ITelebetService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerTelb")]
        GetCustomerTelbRp GetCustomerTelb(GetCustomerTelbRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerTelbInfo")]
        GetCustomerTelbInfoRp GetCustomerTelbInfo(GetCustomerTelbInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerTelbV2")]
        GetCustomerTelbV2Rp GetCustomerTelbV2(GetCustomerTelbV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranInfo")]
        GetTelebetTranInfoRp GetTelebetTranInfo(GetTelebetTranInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPropsChipTran")]
        GetPropsChipTranRp GetPropsChipTran(GetPropsChipTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetRollingRequest")]
        GetTelebetRollingRequestRp GetTelebetRollingRequest(GetTelebetRollingRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranLst")]
        GetTelebetTranLstRp GetTelebetTranLst(GetTelebetTranLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranDtl")]
        GetTelebetTranDtlRp GetTelebetTranDtl(GetTelebetTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranDtl_ByRowID")]
        GetTelebetTranDtl_ByRowIDRp GetTelebetTranDtl_ByRowID(GetTelebetTranDtl_ByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetTranDtl")]
        SetTelebetTranDtlRp SetTelebetTranDtl(SetTelebetTranDtlRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetPropsChipTran")]
        SetTelebetPropsChipTranRp SetTelebetPropsChipTran(SetTelebetPropsChipTranRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessTelebetTranDtl")]
        SetTelebetTranDtlRp SetProcessTelebetTranDtl(SetProcessTelebetTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessTelebetTran")]
        SetProcessTelebetTranRp SetProcessTelebetTran(SetProcessTelebetTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessTelebetRollingSettle")]
        SetProcessTelebetRollingSettleRp SetProcessTelebetRollingSettle(SetProcessTelebetRollingSettleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPropsChipTran")]
        SetPropsChipTranRp SetPropsChipTran(SetPropsChipTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetRollingRequest")]
        SetTelebetRollingRequestRp SetTelebetRollingRequest(SetTelebetRollingRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomerTelebetLog")]
        SetCustomerTelebetLogRp SetCustomerTelebetLog(SetCustomerTelebetLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomer_ByRowID_Telebet")]
        GetCustomer_ByRowID_TelebetRp GetCustomer_ByRowID_Telebet(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionTelebetMovement")]
        ActionTelebetMovementRp ActionTelebetMovement(ActionTelebetMovementRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/UpdateTelebetExtNo")]
        UpdateTelebetExtNoRp UpdateTelebetExtNo(UpdateTelebetExtNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CallPreFundInRequest")]
        CallPreFundInRequestRp CallPreFundInRequest(CallPreFundInRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/WriteCustTelebetLog")]
        WriteCustTelebetLogRp WriteCustTelebetLog(WriteCustTelebetLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/RejectReserveRolling")]
        RejectReserveRollingRp RejectReserveRolling(RejectReserveRollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerTelebetLog_Telebet")]
        GetCustomerTelebetLog_TelebetRp GetCustomerTelebetLog_Telebet(GetCustomerTelebetLog_TelebetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerTelebetReservation_Telebet")]
        GetCustomerTelebetReservation_TelebetRp GetCustomerTelebetReservation_Telebet(GetCustomerTelebetReservation_TelebetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerTelebetTran_Telebet")]
        GetCustomerTelebetTran_TelebetRp GetCustomerTelebetTran_Telebet(GetCustomerTelebetTran_TelebetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerTelebetBuyChipLog")]
        GetCustomerTelebetBuyChipLogRp GetCustomerTelebetBuyChipLog(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChkDuplicateCustomer")]
        GetChkDuplicateCustomerRp GetChkDuplicateCustomer(GetChkDuplicateCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCheckAllCustomer")]
        GetCheckAllCustomerRp GetCheckAllCustomer(GetCheckAllCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSGroupSet_Telb")]
        GetUsrSMSGroupSet_TelbRp GetUsrSMSGroupSet_Telb(GetUsrSMS_TelbRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel_ByUser_Telb")]
        GetUsrSMSTel_ByUser_TelbRp GetUsrSMSTel_ByUser_Telb(GetUsrSMS_TelbRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelbCustCredit")]
        GetTelbCustCreditRp GetTelbCustCredit(GetTelbCustCreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomer")]
        ResponseModels.SetBaseRp SetCustomer(SetCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerChipTranByCustRid")]
        GetCustomerChipTranByCustRidRp GetCustomerChipTranByCustRid(GetCustomerChipTranByCustRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerChipTranByType")]
        GetCustomerChipTranByTypeRp GetCustomerChipTranByType(GetCustomerChipTranByTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerChipTranByRowID_Telebet")]
        GetCustomerChipTranByRowID_TelebetRp GetCustomerChipTranByRowID_Telebet(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerChipTranReturn")]
        GetCustomerChipTranReturnRp GetCustomerChipTranReturn(GetCustomerChipTranReturnRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/UpdateTelbStatus")]
        UpdateTelbStatusRp UpdateTelbStatus(UpdateTelbStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/LockCustomerTelebetRequest")]
        LockCustomerTelebetRequestRp LockCustomerTelebetRequest(LockCustomerTelebetRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CallFundInReadyFastStart")]
        CallFundInReadyFastStartRp CallFundInReadyFastStart(CallFundInReadyFastStartRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CallPreFundInFastStart")]
        CallPreFundInFastStartRp CallPreFundInFastStart(CallPreFundInFastStartRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomerChipTran")]
        ResponseModels.SetBaseRp SetCustomerChipTran(SetCustomerChipTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerChipTranCurrAmtByCustRid_Telebet")]
        GetCustomerChipTranCurrAmtByCustRid_TelebetRp GetCustomerChipTranCurrAmtByCustRid_Telebet(GetCustomerChipTranCurrAmtByCustRid_TelebetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerChipsByCage")]
        GetCustomerChipsByCageRp GetCustomerChipsByCage(GetCustomerChipsByCageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomerChipMovementCentre")]
        SetCustomerChipMovementCentreRp SetCustomerChipMovementCentre(SetCustomerChipMovementCentreRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranLst_Telebet")]
        GetTelebetTranLst_TelebetRp GetTelebetTranLst_Telebet(GetTelebetTranLst_TelebetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranDtlLst_Telebet")]
        GetTelebetTranDtlLst_TelebetRp GetTelebetTranDtlLst_Telebet(GetTelebetTranLst_TelebetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranDtlLst_ByRowID")]
        GetTelebetTranDtlLst_ByRowIDRp GetTelebetTranDtlLst_ByRowID(GetTelebetTranDtlLst_ByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CallPreFundInComplete")]
        SCMv2APIRespModel CallPreFundInComplete(CallPreFundInCompleteRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetExchange")]
        SetTelebetExchangeRp SetTelebetExchange(SetTelebetExchangeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CallPreFundInUpdate")]
        SCMv2APIRespModel CallPreFundInUpdate(long pTelebetTranDtlRowID, decimal pAmount);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayComm")]
        GetBPlayCommRp GetBPlayComm(GetBPlayCommRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetFundOut")]
        SetTelebetFundOutRp SetTelebetFundOut(SetTelebetFundOutRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/PreFundOutComplete")]
        SCMv2APIRespModel PreFundOutComplete(PreFundOutCompleteRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEasyBetGameHistBySessionID")]
        GetEasyBetGameHistBySessionIDRp GetEasyBetGameHistBySessionID(GetEasyBetGameHistBySessionIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEasyBetGameRollingHistBySessionID")]
        GetEasyBetGameRollingHistBySessionIDRp GetEasyBetGameRollingHistBySessionID(GetEasyBetGameRollingHistBySessionIDRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetAgentWalletTranList")]
        GetTelebetAgentWalletTranListRp GetTelebetAgentWalletTranList(GetTelebetAgentWalletTranListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetAgentWalletTranByRowID")]
        GetTelebetAgentWalletTranByRowIDRp GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessTelebetAgentWalletTran")]
        SetProcessTelebetAgentWalletTranRp SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetAgentWalletCashout")]
        SetTelebetAgentWalletCashoutRp SetTelebetAgentWalletCashout(SetTelebetAgentWalletCashoutRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetAgentWalletBalByAgentCodeIn")]
        GetTelebetAgentWalletBalByAgentCodeInRp GetTelebetAgentWalletBalByAgentCodeIn(GetTelebetAgentWalletBalByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetCustomerIDAmountInfo")]
        GetTelebetCustomerIDAmountInfoRp GetTelebetCustomerIDAmountInfo(GetTelebetCustomerIDAmountInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPitLocation")]
        GetPitLocationRp GetPitLocation(GetPitLocationRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetRequestAccountLst")]
        GetTelebetRequestAccountLstRp GetTelebetRequestAccountLst(GetTelebetRequestAccountLstRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetWalletTranList")]
        GetTelebetWalletTranListRp GetTelebetWalletTranList(GetTelebetWalletTranListRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetRollingSettleTran")]
        GetTelebetRollingSettleTranRp GetTelebetRollingSettleTran(GetTelebetRollingSettleTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetWalletTranByRowID")]
        GetTelebetWalletTranByRowIDRp GetTelebetWalletTranByRowID(GetTelebetWalletTranByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetWalletBalByAgentCodeIn")]
        GetTelebetWalletBalByAgentCodeInRp GetTelebetWalletBalByAgentCodeIn(GetTelebetWalletBalByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessTelebetWalletTran")]
        SetProcessTelebetWalletTranRp SetProcessTelebetWalletTran(SetProcessTelebetWalletTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetRequestAccountStatus")]
        SetTelebetRequestAccountStatusRp SetTelebetRequestAccountStatus(SetTelebetRequestAccountStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetWalletCashout")]
        SetTelebetWalletCashoutRp SetTelebetWalletCashout(SetTelebetWalletCashoutRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetWalletTranAmountInfo")]
        GetTelebetWalletTranAmountInfoRp GetTelebetWalletTranAmountInfo(GetTelebetWalletTranAmountInfoRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRefRid")]
        GetDocumentByRefRidRp GetDocumentByRefRid(GetDocumentByRefRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranFundInRequest")]
        GetTelebetTranFundInRequestRp GetTelebetTranFundInRequest(GetTelebetTranFundInRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CallFundInComplete")]
        CallFundInCompleteRp CallFundInComplete(CallFundInCompleteRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CallPropsChipComplete")]
        CallPropsChipCompleteRp CallPropsChipComplete(CallPropsChipCompleteRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CallRetryTelebetPropsChipApprovalCallOutComplete")]
        CallRetryTelebetPropsChipApprovalCallOutCompleteRp CallRetryTelebetPropsChipApprovalCallOutComplete(CallRetryTelebetPropsChipApprovalCallOutCompleteRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranFundInRequestByRowID")]
        GetTelebetTranFundInRequestByRowIDRp GetTelebetTranFundInRequestByRowID(GetTelebetTranFundInRequestByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetPropsChipTranListByRowID")]
        GetTelebetPropsChipTranListByRowIDRp GetTelebetPropsChipTranListByRowID(GetTelebetPropsChipTranListByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CallFundInRequest")]
        CallFundInRequestRp CallFundInRequest(CallFundInRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranPlayTypeInfoList")]
        GetTelebetTranPlayTypeInfoListRp GetTelebetTranPlayTypeInfoList(GetTelebetTranPlayTypeInfoListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessTelebetTranPlayTypeInfo")]
        SetProcessTelebetTranPlayTypeInfoRp SetProcessTelebetTranPlayTypeInfo(SetProcessTelebetTranPlayTypeInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranList")]
        GetTelebetTranListRp GetTelebetTranList(GetTelebetTranListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetPropsChipTranList")]
        GetTelebetPropsChipTranListRp GetTelebetPropsChipTranList(GetTelebetPropsChipTranListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetPropsChipTranListRequest")]
        GetTelebetPropsChipTranListRequestRp GetTelebetPropsChipTranListRequest(GetTelebetPropsChipTranListRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranDtlLst_ByAdmissionID")]
        GetTelebetTranDtlLst_ByAdmissionIDRp GetTelebetTranDtlLst_ByAdmissionID(GetTelebetTranDtlLst_ByAdmissionIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranList_ByAdmissionID")]
        GetTelebetTranList_ByAdmissionIDRp GetTelebetTranList_ByAdmissionID(GetTelebetTranList_ByAdmissionIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessTelebetAdjustRolling")]
        SetProcessTelebetAdjustRollingRp SetProcessTelebetAdjustRolling(SetProcessTelebetAdjustRollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SendTelebetSMS")]
        SendTelebetSMSRp SendTelebetSMS(SendTelebetSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SCMv3_ActionTelebetExchange")]
        SCMv3_ActionTelebetExchangeRp SCMv3_ActionTelebetExchange(SCMv3_ActionTelebetExchangeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/MTB_ActionTelebetExchange")]
        MTB_ActionTelebetExchangeRp MTB_ActionTelebetExchange(MTB_ActionTelebetExchangeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranDtlTransferAllTran")]
        GetTelebetTranDtlTransferAllTranRp GetTelebetTranDtlTransferAllTran(GetTelebetTranDtlTransferAllTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetGameHistByAdmissionID")]
        GetTelebetGameHistByAdmissionIDRp GetTelebetGameHistByAdmissionID(GetTelebetGameHistByAdmissionIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeleBetGameRollingHistByAdmissionID")]
        GetTeleBetGameRollingHistByAdmissionIDRp GetTeleBetGameRollingHistByAdmissionID(GetTeleBetGameRollingHistByAdmissionIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SCMv3_SetTelebetTranDtl")]
        SCMv3_SetTelebetTranDtlRp SCMv3_SetTelebetTranDtl(SCMv3_SetTelebetTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelbCustAvailCredit")]
        GetTelbCustAvailCreditRp GetTelbCustAvailCredit(GetTelbCustAvailCreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranCheckOutByAdmissionID")]
        GetTelebetTranCheckOutByAdmissionIDRp GetTelebetTranCheckOutByAdmissionID(GetTelebetTranCheckOutByAdmissionIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/RetryTeleBetApprovalFundInComplete")]
        RetryTeleBetApprovalFundInCompleteRp RetryTeleBetApprovalFundInComplete(RetryTeleBetApprovalFundInCompleteRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SCMv3_ActionExtGrpConfirm")]
        SCMv3_ActionExtGrpConfirmRp SCMv3_ActionExtGrpConfirm(SCMv3_ActionExtGrpConfirmRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetTranDtlExt")]
        SetTelebetTranDtlExtRp SetTelebetTranDtlExt(SetTelebetTranDtlExtRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetMTBActionWalletFundIn")]
        SetMTBActionWalletFundInRp SetMTBActionWalletFundIn(SetMTBActionWalletFundInRt pRt);



        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetAgentRatioAmountLst")]
        GetTelebetAgentRatioAmountLstRp GetTelebetAgentRatioAmountLst(GetTelebetAgentRatioAmountLstRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetCommSet")]
        SetTelebetCommSetRp SetTelebetCommSet(SetTelebetCommSetRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetCommSet")]
        GetTelebetCommSetRp GetTelebetCommSet(GetTelebetCommSetRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetCompSetOptLst")]
        GetTelebetCompSetOptLstRp GetTelebetCompSetOptLst(RollsMary.Data.RequestModels.OnlyBaseRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetCompanySiteList")]
        GetTelebetCompanySiteListRp GetTelebetCompanySiteList(RollsMary.Data.RequestModels.OnlyBaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMarkerListForOrdering")]
        GetMarkerListForOrderingRp GetMarkerListForOrdering(GetMarkerListForOrderingRt pRt);
    }
}
