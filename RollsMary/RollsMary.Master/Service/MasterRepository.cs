using RollsMary.Master.MasterService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Master.Service {
    public class MasterRepository : IMasterRepository {
        private MasterServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            MasterServiceClient _client = new MasterServiceClient(_certBaseBinding, ConnectionSet.MasterEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IMasterService>(_client);
            return _client;
        }

        public async Task<GenAccessTokenRp> GenAccessToken(string pParam) {
            GenAccessTokenRp _rtn = new GenAccessTokenRp();
            using (var _client = CreateClient()) {
                try {
                    GenAccessTokenRt _rt = new GenAccessTokenRt() { pParam = pParam, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = await _client.GenAccessTokenAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetExcelExportRp> GetExcelExport(string pToken) {
            GetExcelExportRp _rtn = new GetExcelExportRp();
            try {
                using (var _client = CreateClient()) {
                    GetExcelExportRt _rt = new GetExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rtn = await _client.ExcelExportAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }


        public async Task<GetUserRp> GetUser(GetUserRt pRt) {
            GetUserRp _rtn = new GetUserRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUserAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCurrencyRateRp> GetCurrencyRate(string pCurrCode, string pToCurrCode, DateTime? pDate, string pYearMth, string pType, string pIsDefault,
            int pPageSize, int pPageNum, string pSort, char pIsBatch = 'N') {
            GetCurrencyRateRp _rtn = new GetCurrencyRateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCurrencyRateAsync(new GetCurrencyRateRt() {
                        pCurrCode = pCurrCode,
                        pToCurrCode = pToCurrCode,
                        pDate = pDate,
                        pYearMth = pYearMth,
                        pType = pType,
                        pIsDefault = pIsDefault,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bPageSize = pPageSize,
                        bPageNum = pPageNum,
                        bSort = pSort
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetCurrencyRateRp> SetCurrencyRate(GetCurrencyRateResult pData, ActionType pActionBitwise) {
            char _actionType = Func.ActionBitwiseToActionString(pActionBitwise);

            SetCurrencyRateRp _rp = new SetCurrencyRateRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetCurrencyRateAsync(
                        new SetCurrencyRateRt() {
                            pData = pData,
                            bActionType = _actionType,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bCageCodeIn = LoginInfo.wCageCodeIn
                        });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetCompanyRp> GetCompany(GetCompanyRt pRt) {
            GetCompanyRp _rtn = new GetCompanyRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCompanyAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompany_ByRowIDRp> GetCompany_ByRowId(long RowID) {
            GetCompany_ByRowIDRp _rtn = new GetCompany_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompany_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<String> SetCompany(List<GetCompany_ByRowIDResult> pCompanyData) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCompanyAsync(new SetCompanyRt() { pCompanyData = pCompanyData.ToArray(), bMainCompNo = LoginInfo.wCompMainNo, bActionType = 'U' });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region "Role"
        public async Task<GetRoleLstRp> GetRoleLst(GetRoleRt pRt) {
            GetRoleLstRp _rtn = new GetRoleLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRoleLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRoleFunctionList_ByRoleCdRp> GetRoleFunctionList_ByRoleCd(long pRoleRid, string pRoleCd) {
            GetRoleFunctionList_ByRoleCdRp _rtn = new GetRoleFunctionList_ByRoleCdRp();
            using (var _client = CreateClient()) {
                try {
                    GetRoleFunctionList_ByRoleCdRt _rt = new GetRoleFunctionList_ByRoleCdRt() { pRoleCid = pRoleRid, pRoleCd = pRoleCd, bMainCompNo = LoginInfo.wCompMainNo };
                    _rtn = await _client.GetRoleFunctionList_ByRoleCdAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRole_ByRowIDRp> GetRole_ByRowId(long RowID) {
            GetRole_ByRowIDRp _rtn = new GetRole_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRole_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetRole(List<GetRole_ByRowIDResult> pRoleData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetRoleAsync(
                        new SetRoleRt() {
                            pRoleData = pRoleData.ToArray(),
                            bActionType = pActionType,
                            bCageCodeIn = LoginInfo.wCageCodeIn,
                            bMainCompNo = LoginInfo.wCompMainNo
                        });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetFunction(SetFunctionRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (MasterServiceClient _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetFunctionAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> CloneRoleAndRoleProg(CloneRoleAndRoleProgRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CloneRoleAndRoleProgAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetRoleFunction_ByList(List<GetRoleFunctionList_ByRoleCdResult> pRoleFunctionListData, int pCompNo, string pCageCodeIn, long pRoleRid, string pRoleCd) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetRoleFunction_ByListAsync(
                        new SetRoleFunction_ByListRt() {
                            pRoleFunctionListData = pRoleFunctionListData.ToArray(),
                            bMainCompNo = pCompNo,
                            bCageCodeIn = pCageCodeIn,
                            pRoleRid = pRoleRid,
                            pRoleCd = pRoleCd
                        });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRoleList_ByCompNoRp> GetRoleList_ByCompNo(GetRoleList_ByCompNoRt pRt) {
            GetRoleList_ByCompNoRp _rtn = new GetRoleList_ByCompNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRoleList_ByCompNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRoleFunctionList_ByFunctionCdRp> GetRoleFunctionList_ByFunctionCd(GetRoleFunctionList_ByFunctionCdRt pRt) {
            GetRoleFunctionList_ByFunctionCdRp _rtn = new GetRoleFunctionList_ByFunctionCdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRoleFunctionList_ByFunctionCdAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetFunction_ByFunctionCdRp> GetFunction_ByFunctionCd(GetFunction_ByFunctionCdRt pRt) {
            GetFunction_ByFunctionCdRp _rtn = new GetFunction_ByFunctionCdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFunction_ByFunctionCdAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetRoleFunction_ByListModel(SetRoleFunction_ByListModelRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetRoleFunction_ByListModelAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetFunction_RefNumByRoleRp> GetFunction_RefNumByRole(GetFunction_RefNumByRoleRt pRt) {
            GetFunction_RefNumByRoleRp _rtn = new GetFunction_RefNumByRoleRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFunction_RefNumByRoleAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetFunctionAction_RefNumByRoleRp> GetFunctionAction_RefNumByRole(GetFunctionAction_RefNumByRoleRt pRt) {
            GetFunctionAction_RefNumByRoleRp _rtn = new GetFunctionAction_RefNumByRoleRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFunctionAction_RefNumByRoleAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion "Role"

        public async Task<GetUserLstRp> GetUserLst(UserListRt rt) {
            GetUserLstRp _rtn = new GetUserLstRp();
            using (var _client = CreateClient()) {
                try {
                    rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetUserLstAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsr_ByRowIDRp> GetUsr_ByRowId(long RowID) {
            GetUsr_ByRowIDRp _rtn = new GetUsr_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsr_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetUsrRp> SetUsr(List<GetUsr_ByRowIDResult> pUsrData, char pActionType) {
            SetUsrRp _rtn = new SetUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUsrAsync(new SetUsrRt() { pUsrData = pUsrData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetInterestRateLstRp> GetInterestRateLst(GetInterestRateRt pRt) {
            GetInterestRateLstRp _rtn = new GetInterestRateLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetInterestRateLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetInterestRate_ByRowIDRp> GetInterestRate_ByRowId(long RowID) {
            GetInterestRate_ByRowIDRp _rtn = new GetInterestRate_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetInterestRate_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetInterestRate(List<GetInterestRate_ByRowIDResult> pInterestRateData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetInterestRateAsync(
                        new SetInterestRateRt() {
                            pInterestRateData = pInterestRateData.ToArray(),
                            bActionType = pActionType,
                            bMainCompNo = LoginInfo.wCompMainNo
                        });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCurrencyRp> GetCurrency(string pCurrCode) {
            GetCurrencyRp _rtn = new GetCurrencyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCurrencyAsync(new GetCurrencyRt() { pCurrCode = pCurrCode, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetShiftAuthLstRp> GetShiftAuthLst(GetShiftAuthLstRt pRt) {
            GetShiftAuthLstRp _rtn = new GetShiftAuthLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShiftAuthLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetShiftAuth_RowIDRp> GetShiftAuth_RowIDAsync(long RowID) {
            GetShiftAuth_RowIDRp _rtn = new GetShiftAuth_RowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShiftAuth_RowIDAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetShiftAuthMUserRp> GetShiftAuthMUser(GetShiftAuthMUserRt pRt) {
            GetShiftAuthMUserRp _rtn = new GetShiftAuthMUserRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShiftAuthMUserAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetShiftAuth(SetShiftAuthRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetShiftAuthAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentCategoryLstRp> GetAgentCategoryLst(GetAgentCategoryLstRt pRt) {
            GetAgentCategoryLstRp _rtn = new GetAgentCategoryLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentCategoryLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetAgentCategory(List<GetAgentCategoryLstResult> pAgentCategoryLst, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentCategoryAsync(new SetAgentCategoryRt() { pAgentCategoryLst = pAgentCategoryLst.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region Device
        public async Task<GetDeviceListRp> GetDeviceList(GetDeviceListRt pRt) {
            GetDeviceListRp _rtn = new GetDeviceListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetDeviceListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDevice_ByRowIDRp> GetDevice_ByRowId(long RowID) {
            GetDevice_ByRowIDRp _rtn = new GetDevice_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDevice_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetDevice(List<GetDevice_ByRowIDResult> pDeviceData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetDeviceAsync(new SetDeviceRt() { pDeviceData = pDeviceData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        public async Task<GetFunctionByRootRp> GetFunctionByRoot(OnlyBaseRt pRt) {
            GetFunctionByRootRp _rp = new GetFunctionByRootRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetFunctionByRootAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<SetBaseRp> SetAuthorSource(SetAuthorSourceRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetAuthorSourceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rp;
        }


        public async Task<GetDocumentLstRp> GetDocumentLst(GetDocumentLstRt pRt) {
            GetDocumentLstRp _rp = new GetDocumentLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetDocumentLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetDocumentByIdRp> GetDocumentById(long RowId) {
            GetDocumentByIdRp _rp = new GetDocumentByIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetDocumentByIdAsync(new GetByRowIdRt() { RowID = RowId });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<SetBaseRp> SetDocument(SetDocumentRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetDocumentAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rp;
        }

        public async Task<GetUsrSMSTel_ByCompNo_ManageRp> GetUsrSMSTel_ByCompNo_Manage(GetUsrSMSTel_ByCompNo_ManageRt pRt) {
            GetUsrSMSTel_ByCompNo_ManageRp _rp = new GetUsrSMSTel_ByCompNo_ManageRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetUsrSMSTel_ByCompNo_ManageAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<string> SetUsrSMSTel(SetUsrSMSTelRt pRt) {
            string _msg = "";
            using (var _client = CreateClient()) {
                try {
                    _msg = await _client.SetUsrSMSTelAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _msg;
        }

        public async Task<GetCompVIPMembershipClubRp> GetCompVIPMembershipClub(GetCompVIPMembershipClubRt pRt) {
            GetCompVIPMembershipClubRp _rp = new GetCompVIPMembershipClubRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetCompVIPMembershipClubAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<string> SetCompVIPMembershipClub(SetCompVIPMembershipClubRt pRt) {
            string _msg = String.Empty;
            using (var _client = CreateClient()) {
                try {
                    _msg = await _client.SetCompVIPMembershipClubAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _msg;
        }

        public async Task<GetTeamTargetSetRp> GetTeamTargetSetAsync(GetTeamTargetSetRt pRt) {
            GetTeamTargetSetRp _rtn = new GetTeamTargetSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamTargetSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //public async Task<SetQueProcsRp> SetQueProcs(SetQueProcsRt pRt) {
        //    SetQueProcsRp _rp = new SetQueProcsRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rp = await _client.SetQueProcsAsync(pRt);
        //        } catch (Exception _ex) {
        //            throw _ex;
        //        }
        //    }
        //    return _rp;
        //}

        #region SysTable
        public async Task<GetSysTableLstRp> GetSysTableLst(GetSysTableLstRt pRt) {
            GetSysTableLstRp _rtn = new GetSysTableLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetSysTableLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetSysTable(List<GetSysTableLstResult> pData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSysTableAsync(new SetSysTableRt() { pData = pData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSysTableEditRp> GetSysTable_ByItemCode(GetSysTable_ByItemCode_EditRt pRt) {
            GetSysTableEditRp _rtn = new GetSysTableEditRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetSysTable_ByItemCodeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Department
        public async Task<GetDepartmentLstRp> GetDepartmentLst(GetDepartmentLstRt pRt) {
            GetDepartmentLstRp _rtn = new GetDepartmentLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetDepartmentLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDepartment_ByRowIDRp> GetDepartment_ByRowId(long RowID) {
            GetDepartment_ByRowIDRp _rtn = new GetDepartment_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDepartment_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<String> SetDepartment(List<GetDepartment_ByRowIDResult> pDepartmentData, ActionType pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    char _actionType = Func.ActionBitwiseToActionString(pActionType);
                    _rtn = await _client.SetDepartmentAsync(new SetDepartmentRt() { pData = pDepartmentData.ToArray(), bMainCompNo = LoginInfo.wCompMainNo, bActionType = _actionType });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion
        #region ShiftUser
        public async Task<GetShiftUserLstRp> GetShiftUserLst(GetShiftUserLstRt pRt) {
            GetShiftUserLstRp _rtn = new GetShiftUserLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShiftUserLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetShiftUser_RowIDRp> GetShiftUser_RowIDAsync(long RowID) {
            GetShiftUser_RowIDRp _rtn = new GetShiftUser_RowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShiftUser_RowIDAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMUser_ByDeptRp> GetMUser_ByDept(GetMUser_ByDeptRt pRt) {
            GetMUser_ByDeptRp _rtn = new GetMUser_ByDeptRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMUser_ByDeptAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetShiftUser(SetShiftUserRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetShiftUserAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }
        #endregion
        #region CompWinLossComp
        public async Task<GetCompWinLossCompLstRp> GetCompWinLossCompLst(GetCompWinLossCompLstRt pRt) {
            GetCompWinLossCompLstRp _rtn = new GetCompWinLossCompLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCompWinLossCompLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompWinLossComp_ByRowIDRp> GetCompWinLossComp_ByRowId(long RowID) {
            GetCompWinLossComp_ByRowIDRp _rtn = new GetCompWinLossComp_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompWinLossComp_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<String> SetCompWinLossComp(List<GetCompWinLossComp_ByRowIDResult> pCompWinLossCompData, ActionType pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    char _actionType = Func.ActionBitwiseToActionString(pActionType);
                    _rtn = await _client.SetCompWinLossCompAsync(new SetCompWinLossCompRt() { pData = pCompWinLossCompData.ToArray(), bMainCompNo = LoginInfo.wCompMainNo, bActionType = _actionType });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region 部門組別管理
        public GetDepartmentRp GetDepartment() {
            GetDepartmentRp _rtn = new GetDepartmentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetDepartment();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetTeamListRp> GetTeamListAsync(GetTeamListRt GetTeamListRt) {
            GetTeamListRp _rtn = new GetTeamListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamListAsync(GetTeamListRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetTeamMemberListRp> GetTeamMemberListAsync(GetTeamMemberListRt GetTeamMemberListRt) {
            GetTeamMemberListRp _rtn = new GetTeamMemberListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamMembersAsync(GetTeamMemberListRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetNonTeamMemberListRp> GetNonTeamMemberListAsync(GetNonTeamMemberListRt GetNonTeamMemberListRt) {
            GetNonTeamMemberListRp _rtn = new GetNonTeamMemberListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetNonTeamMembersAsync(GetNonTeamMemberListRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public SetTeamRp SetTeam(SetTeamRt pRt, ActionType pType) {
            SetTeamRp _rtn = new SetTeamRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTeam(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetTeamTargetSetRp SetTeamTargetSet(SetTeamTargetSetRt pRt) {
            SetTeamTargetSetRp _rtn = new SetTeamTargetSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTeamTargetSet(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Gift
        public async Task<GetGiftRp> GetGift(GetGiftRt pRt) {
            GetGiftRp _rtn = new GetGiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGiftAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public String SetGift(SetGiftRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetGift(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region EMI

        public CreateCardResponseModel GetBTM_Api_CreateCard(GetBTM_Api_CreateCardRt pRt) {
            CreateCardResponseModel _rtn = new CreateCardResponseModel();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBTM_Api_CreateCard(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public CardTransferResponseModel GetBTM_Api_CardTransfer(GetBTM_Api_CardTransferRt pRt) {
            CardTransferResponseModel _rtn = new CardTransferResponseModel();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBTM_Api_CardTransfer(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        public async Task<GetOperateLocationGrpLstRp> GetOperateLocationGrpLst(GetOperateLocationGrpLstRt pRt) {
            GetOperateLocationGrpLstRp _rtn = new GetOperateLocationGrpLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateLocationGrpLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSpecialSMSSetLstRp> GetSpecialSMSSetLst(GetSpecialSMSSetLstRt pRt) {
            GetSpecialSMSSetLstRp _rtn = new GetSpecialSMSSetLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSpecialSMSSetLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSpecialSMSWorkLstRp> GetSpecialSMSWorkLst(GetSpecialSMSWorkLstRt pRt) {
            GetSpecialSMSWorkLstRp _rtn = new GetSpecialSMSWorkLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSpecialSMSWorkLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetSpecialSMSRp> SetSpecialSMS(SetSpecialSMSRt pRt) {
            SetSpecialSMSRp _rtn = new SetSpecialSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSpecialSMSAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrSMSTel_BySMSGrpRp> GetUsrSMSTel_BySMSGrp(GetUsrSMSTel_BySMSGrpRt pRt) {
            GetUsrSMSTel_BySMSGrpRp _rtn = new GetUsrSMSTel_BySMSGrpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrSMSTel_BySMSGrpAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTeamLst_ByUsrRp> GetTeamLst_ByUsrAsync(GetTeamLst_ByUsrRt pRt) {
            GetTeamLst_ByUsrRp _rtn = new GetTeamLst_ByUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamLst_ByUsrAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTeamMemberLst_ByUsrRp> GetTeamMemberLst_ByUsrAsync(GetTeamMemberLst_ByUsrRt pRt) {
            GetTeamMemberLst_ByUsrRp _rtn = new GetTeamMemberLst_ByUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamMemberLst_ByUsrAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetTeamMember_ByUsrRp> SetTeamMember_ByUsrAsync(SetTeamMember_ByUsrRt pRt) {
            SetTeamMember_ByUsrRp _rtn = new SetTeamMember_ByUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTeamMember_ByUsrAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCategoryLst_ByAgentCodeInRp> GetAgentCategoryLst_ByAgentCodeInAsync(GetAgentCategoryLst_ByAgentCodeInRt pRt) {
            GetAgentCategoryLst_ByAgentCodeInRp _rtn = new GetAgentCategoryLst_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCategoryLst_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompanyPublicIPRp> GetCompanyPublicIPList(GetCompanyPublicIPRt pRt) {
            GetCompanyPublicIPRp _rtn = new GetCompanyPublicIPRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompanyPublicIPAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public SetCompanyPublicIPRp SetCompanyPublicIPList(SetCompanyPublicIPRt pRt) {
            SetCompanyPublicIPRp _rtn = new SetCompanyPublicIPRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCompanyPublicIP(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<SetCompanyCoverageRp> SetCompanyCoverage(SetCompanyCoverageRt pRt) {
            SetCompanyCoverageRp _rtn = new SetCompanyCoverageRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCompanyCoverageAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompanyCoverageLstRp> GetCompanyCoverageLst(GetCompanyCoverageLstRt pRt) {
            GetCompanyCoverageLstRp _rtn = new GetCompanyCoverageLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompanyCoverageLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetCurrencyRateBatchRp SetCurrencyRateBatch(SetCurrencyRateBatchRt pRt) {
            SetCurrencyRateBatchRp _rtn = new SetCurrencyRateBatchRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCurrencyRateBatch(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSMSRecoveryRp> GetSMSRecovery(GetSMSRecoveryRt pRt) {
            GetSMSRecoveryRp _rtn = new GetSMSRecoveryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSMSRecoveryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region crm 場館GPS
        public async Task<GetCompanyGPSLstRp> GetCompanyGPSLst(GetCompanyGPSLstRt pRt) {
            GetCompanyGPSLstRp _rtn = new GetCompanyGPSLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompanyGPSLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        public async Task<GetRollingCentreSpecialSetLstRp> GetRollingCentreSpecialSetLstAsync(GetRollingCentreSpecialSetLstRt pRt) {
            GetRollingCentreSpecialSetLstRp _rtn = new GetRollingCentreSpecialSetLstRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetRollingCentreSpecialSetLstAsync(pRt);
                }

            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;

        }

        public async Task<SetProcessRollingCentreSpecialSetRp> SetProcessRollingCentreSpecialSetAsync(SetProcessRollingCentreSpecialSetRt pRt) {
            SetProcessRollingCentreSpecialSetRp _rtn = new SetProcessRollingCentreSpecialSetRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.SetProcessRollingCentreSpecialSetAsync(pRt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        #region SUNERP LookUpItem
        public GetEditableLookUpItemTypesRp GetEditableLookUpItemTypes() {
            GetEditableLookUpItemTypesRp _rtn = new GetEditableLookUpItemTypesRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetEditableLookUpItemTypes();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetEditableLookUpItemRp> GetEditableLookUpItem(GetEditableLookUpItemRt pRt) {
            GetEditableLookUpItemRp _rtn = new GetEditableLookUpItemRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEditableLookUpItemAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetLookUpItemByRowIDRp> GetLookUpItemByRowID(long RowID) {
            GetLookUpItemByRowIDRp _rtn = new GetLookUpItemByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetLookUpItemByRowIDAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<String> SetLookUpItem(List<GetLookUpItemByRowIDResult> pLookUpItemData, ActionType pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    char _actionType = Func.ActionBitwiseToActionString(pActionType);
                    _rtn = await _client.SetLookUpItemAsync(new SetLookUpItemRt() { pData = pLookUpItemData.ToArray(), pUpdBy = LoginInfo.wUserRid ?? 0, bMainCompNo = LoginInfo.wCompMainNo, bActionType = _actionType });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion
        #region sunerp UsrSMSTel
        public GetTeamTelByRidRp GetTeamTelByRid(GetTeamTelByRidRt pRt) {
            GetTeamTelByRidRp _rtn = new GetTeamTelByRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTeamTelByRid(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetTeamTelByRidRp> GetTeamTelByRidAsync(GetTeamTelByRidRt pRt) {
            GetTeamTelByRidRp _rtn = new GetTeamTelByRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamTelByRidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public string SetUsrSMSTel1(SetUsrSMSTel1Rt pRt) {
            string _msg = "";
            using (var _client = CreateClient()) {
                try {
                    _msg = _client.SetUsrSMSTel1(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _msg;
        }
        #endregion


        public SetSunpplActionCodeFailLogRp SetSunpplActionCodeFailLog(SetSunpplActionCodeFailLogRt pRt) {
            SetSunpplActionCodeFailLogRp _rtn = new SetSunpplActionCodeFailLogRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = _client.SetSunpplActionCodeFailLog(pRt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public string SetAgentScInfo(SetAgentScInfoRt pRt) {
            string _msg = "";
            using (var _client = CreateClient()) {
                try {
                    _msg = _client.SetAgentScInfo(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _msg;
        }

        public string GetLDAP(GetLDAPRt pRt) {
            string _msg = "";
            using (var _client = CreateClient()) {
                try {
                    _msg = _client.GetLDAP(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _msg;
        }

        #region ExcludeUser
        public GetExcludeUserRp GetExcludeUser(GetExcludeUserRt pRt) {
            GetExcludeUserRp _rtn = new GetExcludeUserRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetExcludeUser(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetExcludeUserRp> GetExcludeUserAsync(GetExcludeUserRt pRt) {
            GetExcludeUserRp _rtn = new GetExcludeUserRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetExcludeUserAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public String SetExcludeUser(SetExcludeUserRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetExcludeUser(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUserDeptRp> GetUserDept(GetUserDeptRt pRt) {
            GetUserDeptRp _rtn = new GetUserDeptRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetUserDeptAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        #endregion ExcludeUser

        public GetUsrCheck_ADAccountRp GetUsrCheck_ADAccount(GetUsrCheck_ADAccountRt rt) {
            GetUsrCheck_ADAccountRp _rtn = new GetUsrCheck_ADAccountRp();
            using (var _client = CreateClient()) {
                try {
                    rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetUsrCheck_ADAccount(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }



    }
}
