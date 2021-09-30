using RollsMary.Data.RequestModels.Core;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Core;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IService1" in both code and config file together.
    [ServiceContract]
    public interface ICoreService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoleFunctionList")]
        GetRoleFunctionListRp GetRoleFunctionList(GetRoleFunctionListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoleFunctionList_Offline")]
        GetRoleFunctionList_OfflineRp GetRoleFunctionList_Offline(GetRoleFunctionListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFunctionSort")]
        GetFunctionSortRp GetFunctionSort(GetFunctionSortRt pRt);

        //Core
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/UserLogin")]
        LoginRp UserLogin(UserLoginRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsr")]
        GetUserRp GetUser(GetUserRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetQNData")]
        SetQNDataRp SetQNData(SetQNDataRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeviceIdentityMapping")]
        GetDeviceIdentityMappingRp GetDeviceIdentityMapping(GetDeviceIdentityMappingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDeviceIdentityMapping")]
        SetDeviceIdentityMappingRp SetDeviceIdentityMapping(SetDeviceIdentityMappingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByCodeIn")]
        GetAgentByCodeInRp GetAgentByCodeIn(Data.RequestModels.GetAgentByCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByTelNo")]
        GetAgentByTelNoRp GetAgentByTelNo(GetAgentByTelNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCurrList")]
        GetCurrListRp GetCurrList(GetCurrListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCurrListToCurr")]
        GetCurrListToCurrRp GetCurrListToCurr(GetCurrListRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetCompanyLst")]
        //GetCompanyLstRp GetCompanyLst(CompanyRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCurrency")]
        RollsMary.Wcf.ResponseModels.Core.GetCurrencyRp GetCurrency(GetCurrencyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipList")]
        GetChipListRp GetChipList(GetChipListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompShiftList")]
        GetCompShiftListRp GetCompShiftList(GetCompShiftListRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetPlaceShiftList")]
        //GetPlaceShiftListRp GetPlaceShiftList(GetPlaceShiftListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSwitchCompShift")]
        SetSwitchCompShiftRp SetSwitchCompShift(SetSwitchCompShiftRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetCustomerList")]
        //GetCustomerDtlRp GetCustomerList(CustomerRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetCustomerByRowId")]
        //GetCustomerRp GetCustomerByRowId(GetByRowIdRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CheckBeforeProcess")]
        //CheckProcessRp CheckBeforeProcess(CheckBeforeProcessRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetMAgentByCodeIn")]
        //GetMAgentRp GetMAgentByCodeIn(GetMAgentByCodeInRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetCompCageLst")]
        //GetCompCageRp GetCompCageLst(GetCompCageRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CheckActionCodeExist")]
        //CheckBoolRp CheckActionCodeExist(CheckActionCdRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCiscoStatus")]
        GetCiscoStatusRp GetCiscoStatus(GetCiscoStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLevelSetLst")]
        GetLevelSetLstRp GetLevelSetLst(GetLevelSetLstRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetCountryLst")]
        //GetCountryLstRp GetCountryLst(OnlyBaseRt rt);GetLoginInfo

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CreateUpdCustomer")]
        //OnlyMsgRp CreateUpdCustomer(CreateCustomerRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLoginInfo")]
        GetLoginInfoRp GetLoginInfo(GetLoginInfoRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/WriteErrorLog")]
        ResponseModels.OnlyMsgRp WriteErrorLog(RollsMary.Data.RequestModels.WriteErrorLogRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookUp")]
        GetLookUpRp GetLookUp();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompShift_ByCompNo")]
        GetCompShift_ByCompNoRp GetCompShift_ByCompNo(GetCompShift_ByCompNoRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompany_UserControl")]
        GetCompany_UserControlRp GetCompany_UserControl();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCountryList")]
        GetCountryListRp GetCountryList();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCountryCode")]
        GetCountryCodeRp GetCountryCode(RollsMary.Data.RequestModels.OnlyBaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSysTable")]
        GetSysTableRp GetSysTable();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSysTableType")]
        GetSysTableTypeRp GetSysTableType();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoleList_ByCompNo")]
        GetRoleList_ByCompNoRp GetRoleList_ByCompNo(GetRoleList_ByCompNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckUpdateAppFile")]
        CheckUpdateAppFileRp CheckUpdateAppFile(CheckUpdateAppFileRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTranLogTableList")]
        GetTranLogTableRp GetTranLogTableList();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsr_ByRowId")]
        GetUsr_ByRowIDRp GetUsr_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetManilaCompRollCombo")]
        GetManilaCompRollComboRp GetManilaCompRollCombo(GetManilaCompRollComboRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUsr")]
        SetUsrRp SetUsr(SetUsrRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/WriteApiLog_Core")]
        WriteApiLog_CoreRp WriteApiLog_Core(WriteApiLog_CoreRt pRt);

        //Marker
        //Rolling
        //Expense
        //Settlement
        //Report
        //Foreign
        //BPlay
        //Account

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentLst")]
        GetDocumentLstRp GetDocumentLst(GetDocumentLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollCombo")]
        GetRollComboRp GetRollCombo(GetRollComboRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDepositByRefNo")]
        GetDepositByRefNoRp GetDepositByRefNo(GetDepositByRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOURefNo")]
        GetIOURefNoRp GetIOURefNo(GetIOURefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCRMBookingByBookingRefNo")]
        GetCRMBookingByBookingRefNoRp GetCRMBookingByBookingRefNo(GetCRMBookingByBookingRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAppointmentNotice")]
        GetCreditControlAppointmentNoticeRp GetCreditControlAppointmentNotice();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerCountTelebetTran")]
        GetCustomerCountTelebetTranRp GetCustomerCountTelebetTran(GetCustomerCountTelebetTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetV2TranCount")]
        GetTelebetV2TranCountRp GetTelebetV2TranCount(GetTelebetV2TranCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDepartment")]
        GetDepartmentRp GetDepartment();


        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetCRMLookUp")]
        //GetCRMLookUpRp GetCRMLookUp(GetCRMLookUpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCRMDBLookUp")]
        GetCRMDBLookupRp GetCRMDBLookUp(GetCRMDBLookupRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounter")]
        GetServiceCounterRp GetServiceCounter();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCRMReqBookingQty")]
        GetCRMReqBookingQtyRp GetCRMReqBookingQty(GetCRMReqBookingQtyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustExternalRollDtl")]
        GetCustExternalRollDtlRp GetCustExternalRollDtl(GetCustExternalRollDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditDaySet")]
        GetCreditDaySetRp GetCreditDaySet();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptNoticficationList")]
        GetDeptNoticficationListRp GetDeptNoticficationList(GetDeptNoticficationListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDeptNotification")]
        SetDeptNotificationRp SetDeptNotification(SetDeptNotificationRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeviceList")]
        GetDeviceListRp GetDeviceList(GetDeviceListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetmLookUpList")]
        GetmLookUpListRp GetmLookUpList(GetmLookUpListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetmLookUpCRMList")]
        GetmLookUpCRMListRp GetmLookUpCRMList(GetmLookUpListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAddressList")]
        GetAddressListRp GetAddressList(GetAddressListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAppSIPTelInfoBySIPNumber")]
        GetAppSIPTelInfoBySIPNumberRp GetAppSIPTelInfoBySIPNumber(GetAppSIPTelInfoBySIPNumberRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUnCompletedApprovedAgentApplicationCount")]
        GetUnCompletedApprovedAgentApplicationCountRp GetUnCompletedApprovedAgentApplicationCount(GetUnCompletedApprovedAgentApplicationCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPitRequestCount")]
        GetPitRequestCountRp GetPitRequestCount(GetPitRequestCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCFAgentApplicationCount")]
        GetCFAgentApplicationCountRp GetCFAgentApplicationCount(GetCFAgentApplicationCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranFundInRequestCount")]
        GetTelebetTranFundInRequestCountRp GetTelebetTranFundInRequestCount(GetTelebetTranFundInRequestCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranListCount")]
        GetTelebetTranListCountRp GetTelebetTranListCount(GetTelebetTranListCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetALLRollCombo")]
        GetALLRollComboRp GetALLRollCombo();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerTranCentreCount")]
        GetPokerTranCentreCountRp GetPokerTranCentreCount(GetPokerTranCentreCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerCompanyLst")]
        GetPokerCompanyLstRp GetPokerCompanyLst();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRemittanceTranExchangeCount")]
        GetRemittanceTranExchangeCountRp GetRemittanceTranExchangeCount(GetRemittanceTranExchangeCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHoldChipTranCount")]
        GetHoldChipTranCountRp GetHoldChipTranCount(GetHoldChipTranCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSDisplayTypeList")]
        GetSMSDisplayTypeListRp GetSMSDisplayTypeList();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferRefundCount")]
        GetCashTransferRefundCountRp GetCashTransferRefundCount(GetCashTransferRefundCountRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCName")]
        GetAgentCNameRp GetAgentCName(GetAgentCNameRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetQRCodeInfo")]
        SetQRCodeInfoRp SetQRCodeInfo(SetQRCodeInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUpdateEndPoint")]
        GetUpdateEndPointRp GetUpdateEndPoint(GetUpdateEndPointRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIRAgentApplicationCount")]
        GetIRAgentApplicationCountRp GetIRAgentApplicationCount(GetIRAgentApplicationCountRt pRt);

        #region SUNAPPS
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNAPPS_GetQRCodeData")]
        string SUNAPPS_GetQRCodeData(string pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPitRequestAction_QRCode")]
        SetQRCodeRp SetPitRequestAction_QRCode(SetQRCodeRt pRt);
        #endregion


        #region financeapps
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFinanceAppsLivePitRequestContent")]
        GetFinanceAppsLivePitRequestContentRp GetFinanceAppsLivePitRequestContent(GetFinanceAppsLivePitRequestContentRt pRt);

        #endregion
    }
}
