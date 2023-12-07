using RollsMary.Master.MasterService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Master.Service {
    public interface IMasterRepository {
        Task<GetUserRp> GetUser(GetUserRt pRt);
        Task<GetCurrencyRateRp> GetCurrencyRate(string pCurrCode, string pToCurrCode, DateTime? pDate, string pYearMth, string pType, string pIsDefault, int pPageSize, int pPageNum, string pSort, char pIsBatch = 'N');

        Task<SetCurrencyRateRp> SetCurrencyRate(GetCurrencyRateResult pData, ActionType pActionBitwise);

        Task<GetCompanyRp> GetCompany(GetCompanyRt pRt);

        Task<GetCompany_ByRowIDRp> GetCompany_ByRowId(long RowID);

        Task<String> SetCompany(List<GetCompany_ByRowIDResult> pCompanyData);

        #region "Role"

        Task<GetRoleLstRp> GetRoleLst(GetRoleRt pRt);

        Task<GetFunction_ByFunctionCdRp> GetFunction_ByFunctionCd(GetFunction_ByFunctionCdRt pRt);

        Task<GetRoleList_ByCompNoRp> GetRoleList_ByCompNo(GetRoleList_ByCompNoRt pRt);

        Task<GetRoleFunctionList_ByFunctionCdRp> GetRoleFunctionList_ByFunctionCd(GetRoleFunctionList_ByFunctionCdRt pRt);

        Task<GetRole_ByRowIDRp> GetRole_ByRowId(long RowID);

        Task<SetBaseRp> SetRole(List<GetRole_ByRowIDResult> pRoleData, char pActionType);

        Task<SetBaseRp> SetFunction(SetFunctionRt pRt);

        Task<SetBaseRp> CloneRoleAndRoleProg(CloneRoleAndRoleProgRt pRt);

        Task<GetRoleFunctionList_ByRoleCdRp> GetRoleFunctionList_ByRoleCd(long pRoleRid, string pRoleCd);

        Task<String> SetRoleFunction_ByList(List<GetRoleFunctionList_ByRoleCdResult> pRoleFunctionListData, int pCompNo, string pCageCodeIn, long pRoleCid, string pRoleCd);

        Task<SetBaseRp> SetRoleFunction_ByListModel(SetRoleFunction_ByListModelRt pRt);

        Task<GetFunction_RefNumByRoleRp> GetFunction_RefNumByRole(GetFunction_RefNumByRoleRt pRt);

        Task<GetFunctionAction_RefNumByRoleRp> GetFunctionAction_RefNumByRole(GetFunctionAction_RefNumByRoleRt pRt);

        #endregion "Role"

        Task<GetUserLstRp> GetUserLst(UserListRt rt);
        //Task<GetUsr_ByRowIDRp> GetUsr_ByRowId(long RowID);

        Task<SetUsrRp> SetUsr(List<GetUsr_ByRowIDResult> pUsrData, char pActionType);

        Task<GetInterestRateLstRp> GetInterestRateLst(GetInterestRateRt pRt);

        Task<GetInterestRate_ByRowIDRp> GetInterestRate_ByRowId(long RowID);

        Task<SetBaseRp> SetInterestRate(List<GetInterestRate_ByRowIDResult> pInterestRateData, char pActionType);

        Task<GetCurrencyRp> GetCurrency(string pCurrCode);

        Task<GetShiftAuthLstRp> GetShiftAuthLst(GetShiftAuthLstRt pRt);

        Task<GetShiftAuthMUserRp> GetShiftAuthMUser(GetShiftAuthMUserRt pRt);

        Task<SetBaseRp> SetShiftAuth(SetShiftAuthRt pRt);

        Task<GetAgentCategoryLstRp> GetAgentCategoryLst(GetAgentCategoryLstRt pRt);

        Task<SetBaseRp> SetAgentCategory(List<GetAgentCategoryLstResult> pAgentCategoryLst, char pActionType);

        Task<GetDeviceListRp> GetDeviceList(GetDeviceListRt pRt);

        Task<GetDevice_ByRowIDRp> GetDevice_ByRowId(long RowID);

        Task<SetBaseRp> SetDevice(List<GetDevice_ByRowIDResult> pDeviceData, char pActionType);

        Task<GetCompanyPublicIPRp> GetCompanyPublicIPList(GetCompanyPublicIPRt pRt);

        SetCompanyPublicIPRp SetCompanyPublicIPList(SetCompanyPublicIPRt pRt);

        Task<GetFunctionByRootRp> GetFunctionByRoot(OnlyBaseRt pRt);

        Task<SetBaseRp> SetAuthorSource(SetAuthorSourceRt pRt);

        Task<GetDocumentLstRp> GetDocumentLst(GetDocumentLstRt pRt);

        Task<GetDocumentByIdRp> GetDocumentById(long RowId);

        Task<SetBaseRp> SetDocument(SetDocumentRt pRt);

        Task<GetUsrSMSTel_ByCompNo_ManageRp> GetUsrSMSTel_ByCompNo_Manage(GetUsrSMSTel_ByCompNo_ManageRt pRt);

        Task<string> SetUsrSMSTel(SetUsrSMSTelRt pRt);

        Task<GetCompVIPMembershipClubRp> GetCompVIPMembershipClub(GetCompVIPMembershipClubRt pRt);

        Task<string> SetCompVIPMembershipClub(SetCompVIPMembershipClubRt pRt);

        Task<GetSysTableLstRp> GetSysTableLst(GetSysTableLstRt pRt);

        Task<SetBaseRp> SetSysTable(List<GetSysTableLstResult> pData, char pActionType);

        Task<GetSysTableEditRp> GetSysTable_ByItemCode(GetSysTable_ByItemCode_EditRt pRt);

        Task<GetDepartmentLstRp> GetDepartmentLst(GetDepartmentLstRt pRt);

        Task<GetDepartment_ByRowIDRp> GetDepartment_ByRowId(long RowID);

        Task<String> SetDepartment(List<GetDepartment_ByRowIDResult> pData, ActionType pActionType);

        Task<GetShiftUserLstRp> GetShiftUserLst(GetShiftUserLstRt pRt);

        Task<GetMUser_ByDeptRp> GetMUser_ByDept(GetMUser_ByDeptRt pRt);

        Task<SetBaseRp> SetShiftUser(SetShiftUserRt pRt);

        Task<GetShiftUser_RowIDRp> GetShiftUser_RowIDAsync(long RowID);

        Task<GetCompWinLossCompLstRp> GetCompWinLossCompLst(GetCompWinLossCompLstRt pRt);

        Task<GetCompWinLossComp_ByRowIDRp> GetCompWinLossComp_ByRowId(long RowID);

        Task<String> SetCompWinLossComp(List<GetCompWinLossComp_ByRowIDResult> pData, ActionType pActionType);

        Task<GenAccessTokenRp> GenAccessToken(string pRt);
        Task<GetExcelExportRp> GetExcelExport(string pToken);

        #region 部門組別管理
        GetDepartmentRp GetDepartment();
        Task<GetTeamListRp> GetTeamListAsync(GetTeamListRt GetTeamListRt);
        Task<GetTeamMemberListRp> GetTeamMemberListAsync(GetTeamMemberListRt GetTeamMemberListRt);
        Task<GetNonTeamMemberListRp> GetNonTeamMemberListAsync(GetNonTeamMemberListRt GetNonTeamMemberListRt);
        SetTeamRp SetTeam(SetTeamRt pRt, ActionType type);

        Task<GetTeamTargetSetRp> GetTeamTargetSetAsync(GetTeamTargetSetRt GetTeanTargetSetRt);
        SetTeamTargetSetRp SetTeamTargetSet(SetTeamTargetSetRt pRt);
        #endregion

        //Task<SetQueProcsRp> SetQueProcs(SetQueProcsRt pRt);

        Task<GetGiftRp> GetGift(GetGiftRt pRt);

        String SetGift(SetGiftRt pRt);

        CreateCardResponseModel GetBTM_Api_CreateCard(GetBTM_Api_CreateCardRt pRt);

        CardTransferResponseModel GetBTM_Api_CardTransfer(GetBTM_Api_CardTransferRt pRt);
        Task<GetOperateLocationGrpLstRp> GetOperateLocationGrpLst(GetOperateLocationGrpLstRt pRt);

        Task<GetSpecialSMSSetLstRp> GetSpecialSMSSetLst(GetSpecialSMSSetLstRt pRt);
        Task<GetSpecialSMSWorkLstRp> GetSpecialSMSWorkLst(GetSpecialSMSWorkLstRt pRt);
        Task<SetSpecialSMSRp> SetSpecialSMS(SetSpecialSMSRt pRt);
        Task<GetUsrSMSTel_BySMSGrpRp> GetUsrSMSTel_BySMSGrp(GetUsrSMSTel_BySMSGrpRt pRt);

        Task<GetTeamLst_ByUsrRp> GetTeamLst_ByUsrAsync(GetTeamLst_ByUsrRt pRt);
        Task<GetTeamMemberLst_ByUsrRp> GetTeamMemberLst_ByUsrAsync(GetTeamMemberLst_ByUsrRt pRt);
        Task<SetTeamMember_ByUsrRp> SetTeamMember_ByUsrAsync(SetTeamMember_ByUsrRt pRt);
        Task<GetAgentCategoryLst_ByAgentCodeInRp> GetAgentCategoryLst_ByAgentCodeInAsync(GetAgentCategoryLst_ByAgentCodeInRt pRt);
        SetCurrencyRateBatchRp SetCurrencyRateBatch(SetCurrencyRateBatchRt pRt);
        Task<GetSMSRecoveryRp> GetSMSRecovery(GetSMSRecoveryRt pRt);

        Task<GetRollingCentreSpecialSetLstRp> GetRollingCentreSpecialSetLstAsync(GetRollingCentreSpecialSetLstRt pRt);
        Task<SetProcessRollingCentreSpecialSetRp> SetProcessRollingCentreSpecialSetAsync(SetProcessRollingCentreSpecialSetRt pRt);
        GetTeamTelByRidRp GetTeamTelByRid(GetTeamTelByRidRt pRt);
        Task<GetTeamTelByRidRp> GetTeamTelByRidAsync(GetTeamTelByRidRt pRt);
        String SetUsrSMSTel1(SetUsrSMSTel1Rt pRt);

        GetEditableLookUpItemTypesRp GetEditableLookUpItemTypes();

        Task<GetEditableLookUpItemRp> GetEditableLookUpItem(GetEditableLookUpItemRt pRt);

        Task<GetLookUpItemByRowIDRp> GetLookUpItemByRowID(long RowID);

        Task<String> SetLookUpItem(List<GetLookUpItemByRowIDResult> pLookUpItemData, ActionType pActionType);

        SetSunpplActionCodeFailLogRp SetSunpplActionCodeFailLog(SetSunpplActionCodeFailLogRt pRt);

        string SetAgentScInfo(SetAgentScInfoRt pRt);

        string GetLDAP(GetLDAPRt pRt);

        #region ExcludeUser
        GetExcludeUserRp GetExcludeUser(GetExcludeUserRt pRt);
        Task<GetExcludeUserRp> GetExcludeUserAsync(GetExcludeUserRt pRt);
        String SetExcludeUser(SetExcludeUserRt pRt);
        Task<GetUserDeptRp> GetUserDept(GetUserDeptRt pRt);
        #endregion ExcludeUser

        GetUsrCheck_ADAccountRp GetUsrCheck_ADAccount(GetUsrCheck_ADAccountRt rt);


    }
}
