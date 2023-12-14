using RollsMary.Share.Models;
using RollsMary.TeleBet.TelebetService;
using System.Threading.Tasks;

namespace RollsMary.TeleBet.Service {
    public interface ITelebetRepository {
        Task<ActionTelebetMovementRp> ActionTelebetMovement(ActionTelebetMovementRt pRt);

        WriteCustTelebetLogRp WriteCustTelebetLog(WriteCustTelebetLogRt pRt);

        RejectReserveRollingRp RejectReserveRolling(RejectReserveRollingRt pRt);

        Task<GetCustomerTelebetLog_TelebetRp> GetCustomerTelebetLog_Telebet(GetCustomerTelebetLog_TelebetRt pRt);

        Task<GetCustomerTelebetReservation_TelebetRp> GetCustomerTelebetReservation_Telebet(GetCustomerTelebetReservation_TelebetRt pRt);

        Task<GetCustomerTelebetTran_TelebetRp> GetCustomerTelebetTran_Telebet(GetCustomerTelebetTran_TelebetRt pRt);

        Task<GetCustomerTelbRp> GetCustomerTelb(GetCustomerTelbRt pRt);
        Task<GetCustomerTelbInfoRp> GetCustomerTelbInfo(GetCustomerTelbInfoRt pRt);

        Task<GetCustomerTelbV2Rp> GetCustomerTelbV2(GetCustomerTelbV2Rt pRt);
        Task<GetTelebetTranInfoRp> GetTelebetTranInfo(GetTelebetTranInfoRt pRt);
        Task<GetTelebetTranLstRp> GetTelebetTranLst(GetTelebetTranLstRt pRt);
        Task<GetTelebetTranDtlRp> GetTelebetTranDtl(GetTelebetTranDtlRt pRt);
        Task<GetTelebetTranDtl_ByRowIDRp> GetTelebetTranDtl_ByRowID(GetTelebetTranDtl_ByRowIDRt pRt);
        Task<SetTelebetPropsChipTranRp> SetTelebetPropsChipTran(SetTelebetPropsChipTranRt pData);

        Task<SetTelebetTranDtlRp> SetTelebetTranDtl(GetTelebetTranDtlResult pData, char pActionType);

        Task<SetTelebetTranDtlRp> SetProcessTelebetTranDtl(SetProcessTelebetTranDtlRt pData, char pActionType);
        Task<SetProcessTelebetRollingSettleRp> SetProcessTelebetRollingSettle(SetProcessTelebetRollingSettleRt pData);

        Task<GetPropsChipTranRp> GetPropsChipTran(GetPropsChipTranRt pRt);
        Task<GetTelebetRollingRequestRp> GetTelebetRollingRequest(GetTelebetRollingRequestRt pRt);

        Task<SetProcessTelebetTranRp> SetProcessTelebetTran(GetTelebetTranInfoResult pData, string pIsEasyBetFlow, char pActionType);

        Task<SetPropsChipTranRp> SetPropsChipTran(GetPropsChipTranResult pData, char pActionType);
        Task<SetTelebetRollingRequestRp> SetTelebetRollingRequest(GetTelebetRollingRequestResult pData, char pActionType);

        SetCustomerTelebetLogRp SetCustomerTelebetLog(SetCustomerTelebetLogRt pRt);



        Task<GetCustomerTelebetBuyChipLogRp> GetCustomerTelebetBuyChipLog(GetByRowIdRt pRt);

        GetCustomer_ByRowID_TelebetRp GetCustomer_ByRowID_Telebet(long RowID);

        Task<GetChkDuplicateCustomerRp> GetChkDuplicateCustomer(GetChkDuplicateCustomerRt pRt);

        Task<GetCheckAllCustomerRp> GetCheckAllCustomer(GetCheckAllCustomerRt pRt);

        Task<GetTelbCustCreditRp> GetTelbCustCredit(GetTelbCustCreditRt pRt);

        Task<SetBaseRp> SetCustomer(SetCustomerRt pRt);

        Task<SetBaseRp> SetCustomerChipTran(SetCustomerChipTranRt pRt);

        Task<GetUsrSMSGroupSet_TelbRp> GetUsrSMSGroupSet_TelbAsync(GetUsrSMS_TelbRt pRt);

        Task<GetUsrSMSTel_ByUser_TelbRp> GetUsrSMSTel_ByUser_TelbAsync(GetUsrSMS_TelbRt pRt);

        Task<GetCustomerChipTranByCustRidRp> GetCustomerChipTranByCustRid(GetCustomerChipTranByCustRidRt pRt);

        Task<GetCustomerChipTranByTypeRp> GetCustomerChipTranByType(GetCustomerChipTranByTypeRt pRt);

        Task<GetCustomerChipTranByRowID_TelebetRp> GetCustomerChipTranByRowID_Telebet(long RowID);

        Task<GetCustomerChipTranReturnRp> GetCustomerChipTranReturn(GetCustomerChipTranReturnRt pRt);

        UpdateTelbStatusRp UpdateTelbStatus(UpdateTelbStatusRt pRt);

        LockCustomerTelebetRequestRp LockCustomerTelebetRequest(LockCustomerTelebetRequestRt pRt);

        CallFundInReadyFastStartRp CallFundInReadyFastStart(CallFundInReadyFastStartRt pRt);

        CallPreFundInFastStartRp CallPreFundInFastStart(CallPreFundInFastStartRt pRt);

        GetCustomerChipTranCurrAmtByCustRid_TelebetRp GetCustomerChipTranCurrAmtByCustRid_Telebet(GetCustomerChipTranCurrAmtByCustRid_TelebetRt pRt);

        CallPreFundInRequestRp CallPreFundInRequest(CallPreFundInRequestRt pRt);

        UpdateTelebetExtNoRp UpdateTelebetExtNo(UpdateTelebetExtNoRt pRt);

        Task<GetCustomerChipsByCageRp> GetCustomerChipsByCage(GetCustomerChipsByCageRt pRt);

        Task<SetCustomerChipMovementCentreRp> SetCustomerChipMovementCentre(SetCustomerChipMovementCentreRt pRt);
        Task<GetTelebetTranLst_TelebetRp> GetTelebetTranLst_Telebet(GetTelebetTranLst_TelebetRt pRt);
        Task<GetTelebetTranDtlLst_TelebetRp> GetTelebetTranDtlLst_Telebet(GetTelebetTranLst_TelebetRt pRt);
        Task<GetTelebetTranDtlLst_ByRowIDRp> GetTelebetTranDtlLst_ByRowIDAsync(GetTelebetTranDtlLst_ByRowIDRt pRt);
        GetTelebetTranDtlLst_ByRowIDRp GetTelebetTranDtlLst_ByRowID(GetTelebetTranDtlLst_ByRowIDRt pRt);
        Task<SCMv2APIRespModel> CallPreFundInComplete(CallPreFundInCompleteRt pRt);
        Task<SetTelebetExchangeRp> SetTelebetExchangeAsync(SetTelebetExchangeRt pRt);
        Task<SCMv2APIRespModel> CallPreFundInUpdate(long pTelebetTranDtlRowID, decimal pAmount);
        GetBPlayCommRp GetBPlayComm(GetBPlayCommRt pRt);
        Task<GetBPlayCommRp> GetBPlayCommAsync(GetBPlayCommRt pRt);

        Task<SetTelebetFundOutRp> SetTelebetFundOutAsync(SetTelebetFundOutRt pRt);

        Task<SCMv2APIRespModel> PreFundOutCompleteAsync(PreFundOutCompleteRt pRt);

        Task<GetEasyBetGameHistBySessionIDRp> GetEasyBetGameHistBySessionIDAsync(GetEasyBetGameHistBySessionIDRt pRt);

        Task<GetEasyBetGameRollingHistBySessionIDRp> GetEasyBetGameRollingHistBySessionIDAsync(GetEasyBetGameRollingHistBySessionIDRt pRt);

        Task<GetTelebetAgentWalletTranListRp> GetTelebetAgentWalletTranListAsync(GetTelebetAgentWalletTranListRt pRt);
        Task<GetTelebetAgentWalletTranByRowIDRp> GetTelebetAgentWalletTranByRowIDAsync(GetTelebetAgentWalletTranByRowIDRt pRt);

        Task<SetProcessTelebetAgentWalletTranRp> SetProcessTelebetAgentWalletTranAsync(SetProcessTelebetAgentWalletTranRt pRt);

        Task<SetTelebetAgentWalletCashoutRp> SetTelebetAgentWalletCashoutAsync(SetTelebetAgentWalletCashoutRt pRt);
        Task<GetTelebetAgentWalletBalByAgentCodeInRp> GetTelebetAgentWalletBalByAgentCodeInAsync(GetTelebetAgentWalletBalByAgentCodeInRt pRt);
        Task<GetTelebetCustomerIDAmountInfoRp> GetTelebetCustomerIDAmountInfoAsync(GetTelebetCustomerIDAmountInfoRt pRt);
        Task<GetTelebetRequestAccountLstRp> GetTelebetRequestAccountLstAsync(GetTelebetRequestAccountLstRt pRt);

        Task<GetTelebetWalletTranListRp> GetTelebetWalletTranListAsync(GetTelebetWalletTranListRt pRt);

        Task<GetTelebetRollingSettleTranRp> GetTelebetRollingSettleTranAsync(GetTelebetRollingSettleTranRt pRt);
        Task<GetTelebetWalletTranByRowIDRp> GetTelebetWalletTranByRowIDAsync(GetTelebetWalletTranByRowIDRt pRt);
        Task<GetTelebetWalletBalByAgentCodeInRp> GetTelebetWalletBalByAgentCodeInAsync(GetTelebetWalletBalByAgentCodeInRt pRt);
        Task<SetProcessTelebetWalletTranRp> SetProcessTelebetWalletTranAsync(SetProcessTelebetWalletTranRt pRt);
        Task<SetTelebetRequestAccountStatusRp> SetTelebetRequestAccountStatusAsync(SetTelebetRequestAccountStatusRt pRt);
        Task<SetTelebetWalletCashoutRp> SetTelebetWalletCashoutAsync(SetTelebetWalletCashoutRt pRt);
        Task<GetTelebetWalletTranAmountInfoRp> GetTelebetWalletTranAmountInfoAsync(GetTelebetWalletTranAmountInfoRt pRt);
        Task<GetDocumentByRefRidRp> GetDocumentByRefRidAsync(GetDocumentByRefRidRt pRt);
        Task<GetTelebetTranFundInRequestRp> GetTelebetTranFundInRequestAsync(GetTelebetTranFundInRequestRt pRt);
        Task<CallFundInCompleteRp> CallFundInCompleteAsync(CallFundInCompleteRt pRt);
        Task<GetTelebetTranFundInRequestByRowIDRp> GetTelebetTranFundInRequestByRowIDAsync(GetTelebetTranFundInRequestByRowIDRt pRt);
        Task<CallFundInRequestRp> CallFundInRequestAsync(CallFundInRequestRt pRt);
        Task<GetTelebetTranPlayTypeInfoListRp> GetTelebetTranPlayTypeInfoListAsync(GetTelebetTranPlayTypeInfoListRt pRt);
        Task<SetProcessTelebetTranPlayTypeInfoRp> SetProcessTelebetTranPlayTypeInfoAsync(SetProcessTelebetTranPlayTypeInfoRt pRt);
        Task<GetTelebetTranListRp> GetTelebetTranListAsync(GetTelebetTranListRt pRt);
        GetTelebetTranDtlLst_ByAdmissionIDRp GetTelebetTranDtlLst_ByAdmissionID(GetTelebetTranDtlLst_ByAdmissionIDRt pRt);
        Task<GetTelebetTranList_ByAdmissionIDRp> GetTelebetTranList_ByAdmissionIDAsync(GetTelebetTranList_ByAdmissionIDRt pRt);
        Task<SetProcessTelebetAdjustRollingRp> SetProcessTelebetAdjustRollingAsync(SetProcessTelebetAdjustRollingRt pRt);
        Task<SendTelebetSMSRp> SendTelebetSMSAsync(SendTelebetSMSRt pRt);

        Task<SCMv3_ActionTelebetExchangeRp> SCMv3_ActionTelebetExchangeAsync(SCMv3_ActionTelebetExchangeRt pRt);
        Task<MTB_ActionTelebetExchangeRp> MTB_ActionTelebetExchangeAsync(MTB_ActionTelebetExchangeRt pRt);

        Task<GetTelebetTranDtlTransferAllTranRp> GetTelebetTranDtlTransferAllTranAsync(GetTelebetTranDtlTransferAllTranRt pRt);

        Task<GetTelebetGameHistByAdmissionIDRp> GetTelebetGameHistByAdmissionIDAsync(GetTelebetGameHistByAdmissionIDRt pRt);

        Task<GetTeleBetGameRollingHistByAdmissionIDRp> GetTeleBetGameRollingHistByAdmissionIDAsync(GetTeleBetGameRollingHistByAdmissionIDRt pRt);

        Task<SCMv3_SetTelebetTranDtlRp> SCMv3_SetTelebetTranDtlAsync(SCMv3_SetTelebetTranDtlRt pRt);

        Task<GetTelbCustAvailCreditRp> GetTelbCustAvailCreditAsync(GetTelbCustAvailCreditRt pRt);


        Task<GetTelebetAgentRatioAmountLstRp> GetTelebetAgentRatioAmountLstAsync(GetTelebetAgentRatioAmountLstRt pRt);

        Task<GetTelebetTranCheckOutByAdmissionIDRp> GetTelebetTranCheckOutByAdmissionIDAsync(GetTelebetTranCheckOutByAdmissionIDRt pRt);

        Task<RetryTeleBetApprovalFundInCompleteRp> RetryTeleBetApprovalFundInCompleteAsync(RetryTeleBetApprovalFundInCompleteRt pRt);

        Task<SCMv3_ActionExtGrpConfirmRp> SCMv3_ActionExtGrpConfirmAsync(SCMv3_ActionExtGrpConfirmRt pRt);


        Task<SetTelebetTranDtlExtRp> SetTelebetTranDtlExtAsync(SetTelebetTranDtlExtRt pRt);
        Task<SetMTBActionWalletFundInRp> SetMTBActionWalletFundInAsync(SetMTBActionWalletFundInRt pRt);
        Task<GetTelebetPropsChipTranListRp> GetTelebetPropsChipTranListAsync(GetTelebetPropsChipTranListRt pRt);
        Task<GetTelebetPropsChipTranListRequestRp> GetTelebetPropsChipTranListRequestAsync(GetTelebetPropsChipTranListRequestRt pRt);
        Task<GetTelebetPropsChipTranListByRowIDRp> GetTelebetPropsChipTranListByRowIDAsync(GetTelebetPropsChipTranListByRowIDRt pRt);
        GetTelebetPropsChipTranListByRowIDRp GetTelebetPropsChipTranListByRowID(GetTelebetPropsChipTranListByRowIDRt pRt);
        Task<CallPropsChipCompleteRp> CallPropsChipCompleteAsync(CallPropsChipCompleteRt pRt);
        Task<CallRetryTelebetPropsChipApprovalCallOutCompleteRp> CallRetryTelebetPropsChipApprovalCallOutCompleteAsync(CallRetryTelebetPropsChipApprovalCallOutCompleteRt pRt);
        Task<GetTelebetCommSetRp> GetTelebetCommSetAsync(GetTelebetCommSetRt pRt);
        Task<SetTelebetCommSetRp> SetTelebetCommSetAsync(SetTelebetCommSetRt pRt);

        GetTelebetCompSetOptLstRp GetTelebetCompSetOptLst(OnlyBaseRt pRt);
        GetTelebetCompanySiteListRp GetTelebetCompanySiteList(OnlyBaseRt pRt);

        Task<GetMarkerListForOrderingRp> GetMarkerListForOrderingAsync(GetMarkerListForOrderingRt pRt);
    }
}
