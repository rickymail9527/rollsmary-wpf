using RollsMary.Data.RequestModels.Master;
using RollsMary.Share.Models;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Master;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface IMasterService {

        //Master
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUserLst")]
        GetUserLstRp GetUserLst(UserListRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsr_ByRowId")]
        GetUsr_ByRowIDRp GetUsr_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsr")]
        GetUserRp GetUser(GetUserRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrCheck_ADAccount")]
        GetUsrCheck_ADAccountRp GetUsrCheck_ADAccount(GetUsrCheck_ADAccountRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUsr")]
        SetUsrRp SetUsr(SetUsrRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CreateUpdUser")]
        //ActionCodeRp CreateUpdUser(CreateUsrRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CreateUpdRolePrg")]
        //NewRowRp CreateUpdRolePrg(CreateRoleRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CloneRoleAndPrg")]
        //CloneRoleRp CloneRoleAndPrg(RoleRt rGetRoleProgt);

        #region "Role"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoleLst")]
        GetRoleLstRp GetRoleLst(GetRoleRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoleFunctionList_ByFunctionCd")]
        GetRoleFunctionList_ByFunctionCdRp GetRoleFunctionList_ByFunctionCd(GetRoleFunctionList_ByFunctionCdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFunction_ByFunctionCd")]
        GetFunction_ByFunctionCdRp GetFunction_ByFunctionCd(GetFunction_ByFunctionCdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoleList_ByCompNo")]
        GetRoleList_ByCompNoRp GetRoleList_ByCompNo(Data.RequestModels.Core.GetRoleList_ByCompNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFunction_RefNumByRole")]
        GetFunction_RefNumByRoleRp GetFunction_RefNumByRole(GetFunction_RefNumByRoleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFunctionAction_RefNumByRole")]
        GetFunctionAction_RefNumByRoleRp GetFunctionAction_RefNumByRole(GetFunctionAction_RefNumByRoleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRole")]
        ResponseModels.SetBaseRp SetRole(SetRoleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRole_ByRowId")]
        GetRole_ByRowIDRp GetRole_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoleFunctionList_ByRoleCd")]
        GetRoleFunctionList_ByRoleCdRp GetRoleFunctionList_ByRoleCd(GetRoleFunctionList_ByRoleCdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CloneRoleAndRoleProg")]
        ResponseModels.SetBaseRp CloneRoleAndRoleProg(CloneRoleAndRoleProgRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRoleFunction_ByListModel")]
        ResponseModels.SetBaseRp SetRoleFunction_ByListModel(SetRoleFunction_ByListModelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetFunction")]
        ResponseModels.SetBaseRp SetFunction(SetFunctionRt pRt);

        #endregion "Role"

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetRoleProg")]
        //GetRoleProgRp GetRoleProg(RoleProgRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/DeleteRole")]
        //OnlyMsgRp DeleteRole(RoleProgRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CheckPwdExpiryDate")]
        //CheckBoolRp CheckPwdExpiryDate(OnlyBaseRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetUserByUsrId")]
        //GetUserRp GetUserByUsrId(OnlyBaseRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCurrencyRate")]
        GetCurrencyRateRp GetCurrencyRate(GetCurrencyRateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCurrencyRate")]
        SetCurrencyRateRp SetCurrencyRate(SetCurrencyRateRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/UpdExpiryPwd")]
        //ActionCodeRp UpdExpiryPwd(UpdExpiryDateRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetMenu")]
        //GetMenuRp GetMenu(GetMenuRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompany")]
        GetCompanyRp GetCompany(GetCompanyRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompany_ByRowId")]
        GetCompany_ByRowIDRp GetCompany_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCompany")]
        string SetCompany(SetCompanyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetInterestRateLst")]
        GetInterestRateLstRp GetInterestRateLst(GetInterestRateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetInterestRate_ByRowId")]
        GetInterestRate_ByRowIDRp GetInterestRate_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetInterestRate")]
        ResponseModels.SetBaseRp SetInterestRate(SetInterestRateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCurrency")]
        GetCurrencyRp GetCurrency(GetCurrencyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRoleFunction_ByList")]
        string SetRoleFunction_ByList(SetRoleFunction_ByListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftAuthLst")]
        GetShiftAuthLstRp GetShiftAuthLst(GetShiftAuthLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMUser")]
        GetMUserRp GetMUser(GetMUserRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftAuthMUser")]
        GetShiftAuthMUserRp GetShiftAuthMUser(GetShiftAuthMUserRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetShiftAuth")]
        ResponseModels.SetBaseRp SetShiftAuth(SetShiftAuthRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftAuth_RowID")]
        GetShiftAuth_RowIDRp GetShiftAuth_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCategoryLst")]
        GetAgentCategoryLstRp GetAgentCategoryLst(GetAgentCategoryLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCategory_ByRowID")]
        GetAgentCategory_ByRowIDRp GetAgentCategory_ByRowID(GetAgentCategory_ByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentCategory")]
        ResponseModels.SetBaseRp SetAgentCategory(SetAgentCategoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt);


        //Device
        #region Device

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeviceList")]
        GetDeviceListRp GetDeviceList(GetDeviceListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDevice_ByRowId")]
        GetDevice_ByRowIDRp GetDevice_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDevice")]
        ResponseModels.SetBaseRp SetDevice(SetDeviceRt pRt);

        #endregion Device

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFunctionByRoot")]
        GetFunctionByRootRp GetFunctionByRoot(RollsMary.Data.RequestModels.OnlyBaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAuthorSource")]
        ResponseModels.SetBaseRp SetAuthorSource(SetAuthorSourceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentLst")]
        GetDocumentLstRp GetDocumentLst(GetDocumentLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentById")]
        GetDocumentByIdRp GetDocumentById(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDocument")]
        ResponseModels.SetBaseRp SetDocument(SetDocumentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel_ByCompNo_Manage")]
        GetUsrSMSTel_ByCompNo_ManageRp GetUsrSMSTel_ByCompNo_Manage(GetUsrSMSTel_ByCompNo_ManageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUsrSMSTel")]
        string SetUsrSMSTel(SetUsrSMSTelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompVIPMembershipClub")]
        GetCompVIPMembershipClubRp GetCompVIPMembershipClub(GetCompVIPMembershipClubRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCompVIPMembershipClub")]
        string SetCompVIPMembershipClub(SetCompVIPMembershipClubRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/SetQueProcs")]
        //SetQueProcsRp SetQueProcs(SetQueProcsRt pRt);

        #region SysTable
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSysTableLst")]
        GetSysTableLstRp GetSysTableLst(GetSysTableLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSysTable")]
        ResponseModels.SetBaseRp SetSysTable(SetSysTableRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSysTable_ByItemCode")]
        GetSysTableEditRp GetSysTable_ByItemCode(GetSysTable_ByItemCode_EditRt pRt);
        #endregion

        #region Department
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDepartmentLst")]
        GetDepartmentLstRp GetDepartmentLst(GetDepartmentLstRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDepartment_ByRowId")]
        GetDepartment_ByRowIDRp GetDepartment_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDepartment")]
        string SetDepartment(SetDepartmentRt pRt);
        #endregion

        #region CompWinLossComp
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompWinLossCompLst")]
        GetCompWinLossCompLstRp GetCompWinLossCompLst(GetCompWinLossCompLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompWinLossComp_ByRowId")]
        GetCompWinLossComp_ByRowIDRp GetCompWinLossComp_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCompWinLossComp")]
        string SetCompWinLossComp(SetCompWinLossCompRt pRt);
        #endregion CompWinLossComp

        #region 部門組別管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDepartment")]
        GetDepartmentRp GetDepartment();


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMembers")]
        GetTeamMemberListRp GetTeamMembers(GetTeamMemberListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamList")]
        GetTeamListRp GetTeamList(GetTeamListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetNonTeamMembers")]
        GetNonTeamMemberListRp GetNonTeamMembers(GetNonTeamMemberListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamTargetSet")]
        GetTeamTargetSetRp GetTeamTargetSet(GetTeamTargetSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTeam")]
        SetTeamRp SetTeam(SetTeamRt pRt, Share.Global.Constants.ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTeamTargetSet")]
        SetTeamTargetSetRp SetTeamTargetSet(SetTeamTargetSetRt pRt);
        #endregion

        #region ShiftUser
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftUserLst")]
        GetShiftUserLstRp GetShiftUserLst(GetShiftUserLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMUser_ByDept")]
        GetMUser_ByDeptRp GetMUser_ByDept(GetMUser_ByDeptRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetShiftUser")]
        ResponseModels.SetBaseRp SetShiftUser(SetShiftUserRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftUser_RowID")]
        GetShiftUser_RowIDRp GetShiftUser_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);
        #endregion

        #region Gift

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGift")]
        GetGiftRp GetGift(GetGiftRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGift")]
        string SetGift(SetGiftRt pRt);

        #endregion

        #region EMI
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBTM_Api_CreateCard")]
        CreateCardResponseModel GetBTM_Api_CreateCard(GetBTM_Api_CreateCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBTM_Api_CardTransfer")]
        CardTransferResponseModel GetBTM_Api_CardTransfer(GetBTM_Api_CardTransferRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "GetOperateLocationGrpLst")]
        GetOperateLocationGrpLstRp GetOperateLocationGrpLst(GetOperateLocationGrpLstRt pRt);
        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialSMSSetLst")]
        GetSpecialSMSSetLstRp GetSpecialSMSSetLst(GetSpecialSMSSetLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialSMSWorkLst")]
        GetSpecialSMSWorkLstRp GetSpecialSMSWorkLst(GetSpecialSMSWorkLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSpecialSMS")]
        SetSpecialSMSRp SetSpecialSMS(SetSpecialSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel_BySMSGrp")]
        GetUsrSMSTel_BySMSGrpRp GetUsrSMSTel_BySMSGrp(GetUsrSMSTel_BySMSGrpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamLst_ByUsr")]
        GetTeamLst_ByUsrRp GetTeamLst_ByUsr(GetTeamLst_ByUsrRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMemberLst_ByUsr")]
        GetTeamMemberLst_ByUsrRp GetTeamMemberLst_ByUsr(GetTeamMemberLst_ByUsrRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTeamMember_ByUsr")]
        SetTeamMember_ByUsrRp SetTeamMember_ByUsr(SetTeamMember_ByUsrRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCategoryLst_ByAgentCodeIn")]
        GetAgentCategoryLst_ByAgentCodeInRp GetAgentCategoryLst_ByAgentCodeIn(GetAgentCategoryLst_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompanyPublicIP")]
        GetCompanyPublicIPRp GetCompanyPublicIP(GetCompanyPublicIPRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCompanyPublicIP")]
        SetCompanyPublicIPRp SetCompanyPublicIP(SetCompanyPublicIPRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompanyCoverage")]
        GetCompanyCoverageRp GetCompanyCoverage(GetCompanyCoverageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompanyCoverageLst")]
        GetCompanyCoverageLstRp GetCompanyCoverageLst(GetCompanyCoverageLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCompanyCoverage")]
        SetCompanyCoverageRp SetCompanyCoverage(SetCompanyCoverageRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCurrencyRateBatch")]
        SetCurrencyRateBatchRp SetCurrencyRateBatch(SetCurrencyRateBatchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounterGPSLst")]
        GetCompanyGPSLstRp GetCompanyGPSLst(GetCompanyGPSLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSRecovery")]
        GetSMSRecoveryRp GetSMSRecovery(GetSMSRecoveryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingCentreSpecialSetLst")]
        GetRollingCentreSpecialSetLstRp GetRollingCentreSpecialSetLst(GetRollingCentreSpecialSetLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessRollingCentreSpecialSet")]
        SetProcessRollingCentreSpecialSetRp SetProcessRollingCentreSpecialSet(SetProcessRollingCentreSpecialSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamTelByRid")]
        GetTeamTelByRidRp GetTeamTelByRid(GetTeamTelByRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUsrSMSTel1")]
        string SetUsrSMSTel1(SetUsrSMSTel1Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEditableLookUpItemTypes")]
        GetEditableLookUpItemTypesRp GetEditableLookUpItemTypes();


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEditableLookUpItem")]
        GetEditableLookUpItemRp GetEditableLookUpItem(GetEditableLookUpItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookUpItemByRowID")]
        GetLookUpItemByRowIDRp GetLookUpItemByRowID(RollsMary.Data.RequestModels.GetByRowIdRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetLookUpItem")]
        string SetLookUpItem(SetLookUpItemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSunpplActionCodeFailLog")]
        SetSunpplActionCodeFailLogRp SetSunpplActionCodeFailLog(SetSunpplActionCodeFailLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentScInfoRt")]
        string SetAgentScInfo(SetAgentScInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExcludeUser")]
        GetExcludeUserRp GetExcludeUser(GetExcludeUserRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetExcludeUser")]
        string SetExcludeUser(SetExcludeUserRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUserDept")]
        GetUserDeptRp GetUserDept(GetUserDeptRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLDAP")]
        string GetLDAP(GetLDAPRt pRt);
    }
}