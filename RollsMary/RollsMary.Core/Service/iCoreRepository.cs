using RollsMary.Core.CoreService;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Core.Service {

    public interface ICoreRepository {

        Task<GetUserRp> GetUser(GetUserRt pRt);

        Task<GetRoleFunctionListRp> GetRoleFunctionListAsync(string bUsrId);

        GetRoleFunctionListRp GetRoleFunctionList(string bUsrId);

        Task<GetRoleFunctionList_OfflineRp> GetRoleFunctionList_OfflineAsync(string bUsrId);

        GetRoleFunctionList_OfflineRp GetRoleFunctionList_Offline(string bUsrId);

        Task<GetFunctionSortRp> GetFunctionSort(long pRowID);

        GetLoginInfoRp GetLoginInfo(GetLoginInfoRt pRt);

        Task<GetLoginInfoRp> GetLoginInfoAsync(GetLoginInfoRt pRt);

        Task<GetLookUpRp> GetLookUpAsync();

        GetLookUpRp GetLookUp();

        GetCiscoStatusRp GetCiscoStatus(GetCiscoStatusRt pRt);

        Task<GetLevelSetLstRp> GetLevelSet(GetLevelSetLstRt pRt);

        Task<GetCompShiftListRp> GetCompShiftList(GetCompShiftListRt pRt);

        //Task<GetPlaceShiftListRp> GetPlaceShiftList(GetPlaceShiftListRt pRt);

        Task<SetSwitchCompShiftRp> SetSwitchCompShift(SetSwitchCompShiftRt pRt);

        Task<GetCompShift_ByCompNoRp> GetCompShift_ByCompNo(int pCompNo, string pCageCodeIn);

        Task<GetCompany_UserControlRp> GetCompany_UserControlAsync();

        GetCompany_UserControlRp GetCompany_UserControl();

        Task<LoginRp> ProcessLogin(UserLoginRt pRt);

        GetCurrListRp GetCurrList(GetCurrListRt pRt);

        GetCurrListToCurrRp GetCurrListToCurr(GetCurrListRt pRt);

        Task<GetCurrencyRp> GetCurrency(GetCurrencyRt pRt);

        Task<GetChipListRp> GetChipList(GetChipListRt pRt);

        Task<GetCountryListRp> GetCountryList();

        Task<GetCountryCodeRp> GetCountryCode();

        GetSysTableRp GetSysTable();

        Task<GetSysTableTypeRp> GetSysTableType();

        Task<GetRoleList_ByCompNoRp> GetRoleList_ByCompNo(GetRoleList_ByCompNoRt pRt);

        Task<CheckUpdateAppFileRp> CheckUpdateAppFileAsync(CheckUpdateAppFileRt pRt);

        CheckUpdateAppFileRp CheckUpdateAppFile(CheckUpdateAppFileRt pRt, string pLocationGrp);

        Task<GetTranLogTableRp> GetTranLogTableList();

        Task<GetUsr_ByRowIDRp> GetUsr_ByRowId(long RowID);

        Task<SetUsrRp> SetUsr(List<GetUsr_ByRowIDResult> pUsrData, char pActionType, bool pUpdateUser);

        Task<GetManilaCompRollComboRp> GetManilaCompRollCombo(GetManilaCompRollComboRt pRt);

        Task<GetDocumentLstRp> GetDocumentLst(GetDocumentLstRt pRt);

        Task<GetRollComboRp> GetRollCombo(GetRollComboRt pRt);

        Task<GetDepositByRefNoRp> GetDepositByRefNo(GetDepositByRefNoRt pRt);

        Task<GetIOURefNoRp> GetIOURefNo(GetIOURefNoRt pRt);

        GetCRMBookingByBookingRefNoRp GetCRMBookingByBookingRefNo(GetCRMBookingByBookingRefNoRt pRt);

        Task<GetCustomerCountTelebetTranRp> GetCustomerCountTelebetTran(GetCustomerCountTelebetTranRt pRt);

        Task<GetTelebetV2TranCountRp> GetTelebetV2TranCount(GetTelebetV2TranCountRt pRt);

        GetAgentByCodeInRp GetAgentByCodeIn(GetAgentByCodeInRt pRt);

        GetAgentByTelNoRp GetAgentByTelNo(GetAgentByTelNoRt pRt);

        Task<SetQNDataRp> SetQNData(SetQNDataRt pRt);

        Task<GetDeviceIdentityMappingRp> GetDeviceIdentityMapping(GetDeviceIdentityMappingRt pRt);

        Task<SetDeviceIdentityMappingRp> SetDeviceIdentityMapping(SetDeviceIdentityMappingRt pRt);

        Task<GetCreditControlAppointmentNoticeRp> GetCreditControlAppointmentNotice();

        Task<GetDepartmentRp> GetDepartment();

        GetCRMDBLookupRp GetCRMDBLookUp(GetCRMDBLookupRt pRt);

        GetServiceCounterRp GetServiceCounter();

        GetCRMReqBookingQtyRp GetCRMReqBookingQty(GetCRMReqBookingQtyRt pRt);

        Task<GetCustExternalRollDtlRp> GetCustExternalRollDtl(GetCustExternalRollDtlRt pRt);

        Task<GetCreditDaySetRp> GetCreditDaySetAsync();

        Task<GetDeptNoticficationListRp> GetDeptNoticficationListAsync(GetDeptNoticficationListRt pRt);

        Task<SetDeptNotificationRp> SetDeptNotificationAsync(SetDeptNotificationRt pRt);

        Task<WriteApiLog_CoreRp> WriteApiLog_Core(WriteApiLog_CoreRt pRt);

        Task<GetDeviceListRp> GetDeviceListAsync(GetDeviceListRt pRt);

        Task<GetmLookUpListRp> GetmLookUpListAsync(GetmLookUpListRt pRt);

        Task<GetmLookUpCRMListRp> GetmLookUpCRMListAsync(GetmLookUpListRt pRt);

        GetAddressListRp GetAddressList(GetAddressListRt pRt);

        Task<GetAddressListRp> GetAddressListAsync(GetAddressListRt pRt);

        GetAppSIPTelInfoBySIPNumberRp GetAppSIPTelInfoBySIPNumber(GetAppSIPTelInfoBySIPNumberRt pRt);

        Task<GetUnCompletedApprovedAgentApplicationCountRp> GetUnCompletedApprovedAgentApplicationCountAsync(GetUnCompletedApprovedAgentApplicationCountRt pRt);

        Task<GetPitRequestCountRp> GetPitRequestCount(GetPitRequestCountRt pRt);

        Task<GetCFAgentApplicationCountRp> GetCFAgentApplicationCount(GetCFAgentApplicationCountRt pRt);

        Task<GetTelebetTranFundInRequestCountRp> GetTelebetTranFundInRequestCountAsync(GetTelebetTranFundInRequestCountRt pRt);

        Task<GetTelebetTranListCountRp> GetTelebetTranListCountAsync(GetTelebetTranListCountRt pRt);

        Task<GetALLRollComboRp> GetALLRollCombo();
        GetPokerCompanyLstRp GetPokerCompanyLst();

        Task<GetPokerTranCentreCountRp> GetPokerTranCentreCountAsync(GetPokerTranCentreCountRt pRt);

        Task<GetRemittanceTranExchangeCountRp> GetRemittanceTranExchangeCount(GetRemittanceTranExchangeCountRt pRt);

        Task<GetHoldChipTranCountRp> GetHoldChipTranCount(GetHoldChipTranCountRt pRt);

        GetSMSDisplayTypeListRp GetSMSDisplayTypeList();

        Task<GetCashTransferRefundCountRp> GetCashTransferRefundCountAsync(GetCashTransferRefundCountRt pRt);

        GetAgentCNameRp GetAgentCName(GetAgentCNameRt pRt);

        SetQRCodeInfoRp SetQRCodeInfo(SetQRCodeInfoRt pRt);

        GetUpdateEndPointRp GetUpdateEndPoint(GetUpdateEndPointRt pRt);

        Task<GetIRAgentApplicationCountRp> GetIRAgentApplicationCount(GetIRAgentApplicationCountRt pRt);

        #region sunapps
        string SUNAPPS_GetQRCodeData(string pRt);

        SetQRCodeRp SetPitRequestAction_QRCode(SetQRCodeRt pRt);
        #endregion

        #region financeapps
        GetFinanceAppsLivePitRequestContentRp GetFinanceAppsLivePitRequestContent(GetFinanceAppsLivePitRequestContentRt pRt);
        #endregion
    }
}
