using RollsMary.Core.CoreService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.ServiceModel;
using System.Threading.Tasks;

namespace RollsMary.Core.Service {

    public class CoreRepository : ICoreRepository {

        public CoreRepository() {
            if (string.IsNullOrWhiteSpace(Acs.Gz.ServiceModel.CertEncode.CertEncodeValue))
                Acs.Gz.ServiceModel.CertEncode.CertEncodeValue = "AwAAAAEAAAAUAAAAD5ds3wO/O/D/qXDb2d8uSC/50LUgAAAAAQAAAAADAAAwggL8MIIB6KADAgECAhAyBX5RvhDZu0xU/iU1Sr30MAkGBSsOAwIdBQAwFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmMB4XDTE0MTIzMTE2MDAwMFoXDTQ5MTIzMTE2MDAwMFowFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAwvhWL99VFoZ/V7g1u70KMwmi5JkKFe59cg0uIPldB5xyfycxba2rEZpXBSfux6Jx/W0ehuUCR7zHP771h961tCqBqqa2pHdu7Cf6oqr3QEsjXX94CiET6Wln8s8MA0kRMDJSPZrrBb3uigubbkq09NdFW+NMxwraLNixz6SJ7lH3+g/taCPqVUJWGUWKBsrN7WSF6w70ByVND2CAxmhId7D9JxWsR1E5Qn73+Ql4+Gji4K8s3+JaPqAypmFJK8zRs3r5QrWbWjn2odohJG9TgiiIBPijkHQy8PXUhyFoGWO6xZJqwqrrFYjkxmZX/1EuvAwP2tQ8BfAL1wVLMgyFDwIDAQABo0wwSjBIBgNVHQEEQTA/gBBW7WD3R71CWmBNfWHKLh9NoRkwFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmghAyBX5RvhDZu0xU/iU1Sr30MAkGBSsOAwIdBQADggEBAJBUxjl7FBpvdEKORgRzGEaFbkZI+DTho0pJdKwZ9qbYt2qtXxuJoWk8w1ceCgheZDmLt3LWLqf0cO5C6Ij0qITG59PBHanQY9yTbTq8TugMbfjTfIdLr6gycicdvVjGPOXqanLdAJaJP7XTvJOQMGBdOVBvO1K6cttduV0iA7nmh53vxNAiLH6hnevXjwQm4MDetzOd9TABUTkQDLUTK3qH0GaD22IejOX9dxf8AEvPAyTIPTuDLJMDy+wqEPfAFF2due6cXZnJ9Av9tHFNhnitrukpgdGAeKz20fsLV6VrYG6hvADr3XtdhmbzUVkSXllYb7JImomGHeYDvSmRW9w=";
        }

        private CoreServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            CoreServiceClient _client = new CoreServiceClient(_certBaseBinding, ConnectionSet.CoreEndpointAddress);
            Share.Utils.ConfigureCustomBinding<ICoreService>(_client);
            return _client;
        }

        private CoreServiceClient CreateClientWithEndPoint(string pEndPoint) {
            //WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            //_certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            //_certBaseBinding.Security.Message.EstablishSecurityContext = false;
            //CoreServiceClient _client = new CoreServiceClient(_certBaseBinding, new EndpointAddress(pEndPoint + "CoreService.svc"));
            //Acs.Gz.ServiceModel.Proxy<CoreService.ICoreService>.Configure(_client);
            //return _client;

            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            CoreServiceClient _client = new CoreServiceClient(_certBaseBinding, new EndpointAddress(pEndPoint + "CoreService.svc"));
            Share.Utils.ConfigureCustomBinding<ICoreService>(_client);
            return _client;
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

        //not async
        public GetAgentByCodeInRp GetAgentByCodeIn(GetAgentByCodeInRt pRt) {
            GetAgentByCodeInRp _rtn = new GetAgentByCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentByCodeIn(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        //not async
        public GetAgentByTelNoRp GetAgentByTelNo(GetAgentByTelNoRt pRt) {
            GetAgentByTelNoRp _rtn = new GetAgentByTelNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentByTelNo(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetQNDataRp> SetQNData(SetQNDataRt pRt) {
            SetQNDataRp _rtn = new SetQNDataRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetQNDataAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDeviceIdentityMappingRp> GetDeviceIdentityMapping(GetDeviceIdentityMappingRt pRt) {
            GetDeviceIdentityMappingRp _rtn = new GetDeviceIdentityMappingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDeviceIdentityMappingAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetDeviceIdentityMappingRp> SetDeviceIdentityMapping(SetDeviceIdentityMappingRt pRt) {
            SetDeviceIdentityMappingRp _rtn = new SetDeviceIdentityMappingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetDeviceIdentityMappingAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRoleFunctionListRp GetRoleFunctionList(string pUsrId) {
            GetRoleFunctionListRp _rtn = new GetRoleFunctionListRp();
            using (var _client = CreateClient()) {
                try {
                    GetRoleFunctionListRt _rt = new GetRoleFunctionListRt() { pUsrId = pUsrId, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = _client.GetRoleFunctionList(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRoleFunctionListRp> GetRoleFunctionListAsync(string pUsrId) {
            GetRoleFunctionListRp _rtn = new GetRoleFunctionListRp();
            using (var _client = CreateClient()) {
                try {
                    GetRoleFunctionListRt _rt = new GetRoleFunctionListRt() { pUsrId = pUsrId, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = await _client.GetRoleFunctionListAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public GetRoleFunctionList_OfflineRp GetRoleFunctionList_Offline(string pUsrId) {
            GetRoleFunctionList_OfflineRp _rtn = new GetRoleFunctionList_OfflineRp();
            using (var _client = CreateClient()) {
                try {
                    GetRoleFunctionListRt _rt = new GetRoleFunctionListRt() { pUsrId = pUsrId, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = _client.GetRoleFunctionList_Offline(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRoleFunctionList_OfflineRp> GetRoleFunctionList_OfflineAsync(string pUsrId) {
            GetRoleFunctionList_OfflineRp _rtn = new GetRoleFunctionList_OfflineRp();
            using (var _client = CreateClient()) {
                try {
                    GetRoleFunctionListRt _rt = new GetRoleFunctionListRt() { pUsrId = pUsrId, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = await _client.GetRoleFunctionList_OfflineAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetFunctionSortRp> GetFunctionSort(long pRowID) {
            GetFunctionSortRp _rtn = new GetFunctionSortRp();
            using (var _client = CreateClient()) {
                try {
                    GetFunctionSortRt _rt = new GetFunctionSortRt() { pRowID = pRowID };
                    _rtn = await _client.GetFunctionSortAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetLookUpRp> GetLookUpAsync() {
            GetLookUpRp _rtn = new GetLookUpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetLookUpAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetLookUpRp GetLookUp() {
            GetLookUpRp _rtn = new GetLookUpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetLookUp();
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCiscoStatusRp GetCiscoStatus(GetCiscoStatusRt pRt) {
            GetCiscoStatusRp _rtn = new GetCiscoStatusRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCiscoStatus(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetLevelSetLstRp> GetLevelSet(GetLevelSetLstRt pRt) {
            GetLevelSetLstRp _rtn = new GetLevelSetLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetLevelSetLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompShiftListRp> GetCompShiftList(GetCompShiftListRt pRt) {
            GetCompShiftListRp _rtnList = new GetCompShiftListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetCompShiftListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        //public async Task<GetPlaceShiftListRp> GetPlaceShiftList(GetPlaceShiftListRt pRt) {
        //    GetPlaceShiftListRp _rtnList = new GetPlaceShiftListRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtnList = await _client.GetPlaceShiftListAsync(pRt);
        //        } catch (Exception _ex) {
        //            throw _ex;
        //        }
        //    }
        //    return _rtnList;
        //}

        public async Task<SetSwitchCompShiftRp> SetSwitchCompShift(SetSwitchCompShiftRt pRt) {
            SetSwitchCompShiftRp _rtn = new SetSwitchCompShiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSwitchCompShiftAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompShift_ByCompNoRp> GetCompShift_ByCompNo(int pCompNo, string pCageCodeIn) {
            GetCompShift_ByCompNoRp _rtn = new GetCompShift_ByCompNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompShift_ByCompNoAsync(new GetCompShift_ByCompNoRt() { pCompNo = pCompNo, pCageCodeIn = pCageCodeIn });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompany_UserControlRp> GetCompany_UserControlAsync() {
            GetCompany_UserControlRp _rtn = new GetCompany_UserControlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCompany_UserControlAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCompany_UserControlRp GetCompany_UserControl() {
            GetCompany_UserControlRp _rtn = new GetCompany_UserControlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCompany_UserControl();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetLoginInfoRp GetLoginInfo(GetLoginInfoRt pRt) {
            GetLoginInfoRp _rtn = new GetLoginInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetLoginInfo(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetLoginInfoRp> GetLoginInfoAsync(GetLoginInfoRt pRt) {
            GetLoginInfoRp _rtn = new GetLoginInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetLoginInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<LoginRp> ProcessLogin(UserLoginRt pRt) {
            LoginRp _rtn = new LoginRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.UserLoginAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCurrListRp GetCurrList(GetCurrListRt pRt) {
            GetCurrListRp _rtn = new GetCurrListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCurrList(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetCurrListToCurrRp GetCurrListToCurr(GetCurrListRt pRt) {
            GetCurrListToCurrRp _rtn = new GetCurrListToCurrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCurrListToCurr(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCurrencyRp> GetCurrency(GetCurrencyRt pRt) {
            GetCurrencyRp _rtn = new GetCurrencyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCurrencyAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipListRp> GetChipList(GetChipListRt pRt) {
            GetChipListRp _rtn = new GetChipListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCountryListRp> GetCountryList() {
            GetCountryListRp _rtn = new GetCountryListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCountryListAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCountryCodeRp> GetCountryCode() {
            GetCountryCodeRp _rtn = new GetCountryCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCountryCodeAsync(new OnlyBaseRt() { });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetSysTableRp GetSysTable() {
            GetSysTableRp _rtn = new GetSysTableRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSysTable();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSysTableTypeRp> GetSysTableType() {
            GetSysTableTypeRp _rtn = new GetSysTableTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSysTableTypeAsync();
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
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<CheckUpdateAppFileRp> CheckUpdateAppFileAsync(CheckUpdateAppFileRt pRt) {
            CheckUpdateAppFileRp _rtn = new CheckUpdateAppFileRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CheckUpdateAppFileAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public CheckUpdateAppFileRp CheckUpdateAppFile(CheckUpdateAppFileRt pRt, string pUpdateEndPoint) {
            CheckUpdateAppFileRp _rtn = new CheckUpdateAppFileRp();
            if (string.IsNullOrEmpty(pUpdateEndPoint)) {
                using (var _client = CreateClient()) {
                    try {
                        _rtn = _client.CheckUpdateAppFile(pRt);
                    } catch (Exception _ex) {
                        throw _ex;
                    }
                }
            } else {
                using (var _client = CreateClientWithEndPoint(pUpdateEndPoint)) {
                    try {
                        _rtn = _client.CheckUpdateAppFile(pRt);
                    } catch (Exception _ex) {
                        throw _ex;
                    }
                }
            }
            return _rtn;
        }

        public async Task<GetTranLogTableRp> GetTranLogTableList() {
            GetTranLogTableRp _rtn = new GetTranLogTableRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTranLogTableListAsync();
                } catch (Exception _ex) {
                    throw _ex;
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

        public async Task<SetUsrRp> SetUsr(List<GetUsr_ByRowIDResult> pUsrData, char pActionType, bool pUpdateUser) {
            SetUsrRp _rtn = new SetUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUsrAsync(
                        new SetUsrRt() {
                            pUsrData = pUsrData.ToArray(),
                            bActionType = pActionType,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            pUpdateUser = pUpdateUser
                        });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetManilaCompRollComboRp> GetManilaCompRollCombo(GetManilaCompRollComboRt pRt) {
            GetManilaCompRollComboRp _rtnList = new GetManilaCompRollComboRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetManilaCompRollComboAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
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

        public async Task<GetRollComboRp> GetRollCombo(GetRollComboRt pRt) {
            GetRollComboRp _rtnList = new GetRollComboRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetRollComboAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetDepositByRefNoRp> GetDepositByRefNo(GetDepositByRefNoRt pRt) {
            GetDepositByRefNoRp _rtnList = new GetDepositByRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetDepositByRefNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetIOURefNoRp> GetIOURefNo(GetIOURefNoRt pRt) {
            GetIOURefNoRp _rtnList = new GetIOURefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetIOURefNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public GetCRMBookingByBookingRefNoRp GetCRMBookingByBookingRefNo(GetCRMBookingByBookingRefNoRt pRt) {
            GetCRMBookingByBookingRefNoRp _rtnList = new GetCRMBookingByBookingRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = _client.GetCRMBookingByBookingRefNo(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetCustomerCountTelebetTranRp> GetCustomerCountTelebetTran(GetCustomerCountTelebetTranRt pRt) {
            GetCustomerCountTelebetTranRp _rtnList = new GetCustomerCountTelebetTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetCustomerCountTelebetTranAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetTelebetV2TranCountRp> GetTelebetV2TranCount(GetTelebetV2TranCountRt pRt) {
            GetTelebetV2TranCountRp _rtnList = new GetTelebetV2TranCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetTelebetV2TranCountAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetCreditControlAppointmentNoticeRp> GetCreditControlAppointmentNotice() {
            GetCreditControlAppointmentNoticeRp _rtnList = new GetCreditControlAppointmentNoticeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetCreditControlAppointmentNoticeAsync();
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetDepartmentRp> GetDepartment() {
            GetDepartmentRp _rtn = new GetDepartmentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDepartmentAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public GetCRMDBLookupRp GetCRMDBLookUp(GetCRMDBLookupRt pRt) {
            GetCRMDBLookupRp _rtn = new GetCRMDBLookupRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCRMDBLookUp(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //服務端已刪除該方法，這裡去掉
        public GetServiceCounterRp GetServiceCounter() {
            GetServiceCounterRp _rtn = new GetServiceCounterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetServiceCounter();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCRMReqBookingQtyRp GetCRMReqBookingQty(GetCRMReqBookingQtyRt pRt) {
            var _rtn = new GetCRMReqBookingQtyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCRMReqBookingQty(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustExternalRollDtlRp> GetCustExternalRollDtl(GetCustExternalRollDtlRt pRt) {
            GetCustExternalRollDtlRp _rtn = new GetCustExternalRollDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustExternalRollDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditDaySetRp> GetCreditDaySetAsync() {
            GetCreditDaySetRp _rtn = new GetCreditDaySetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditDaySetAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDeptNoticficationListRp> GetDeptNoticficationListAsync(GetDeptNoticficationListRt pRt) {
            GetDeptNoticficationListRp _rtn = new GetDeptNoticficationListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDeptNoticficationListAsync(pRt);
                    _rtn.wRecordCount = _rtn.wLst.Length > 0 ? _rtn.wLst[0].wCnt : 0;
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetDeptNotificationRp> SetDeptNotificationAsync(SetDeptNotificationRt pRt) {
            SetDeptNotificationRp _rtn = new SetDeptNotificationRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetDeptNotificationAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<WriteApiLog_CoreRp> WriteApiLog_Core(WriteApiLog_CoreRt pRt) {
            WriteApiLog_CoreRp _rtn = new WriteApiLog_CoreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.WriteApiLog_CoreAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDeviceListRp> GetDeviceListAsync(GetDeviceListRt pRt) {
            GetDeviceListRp _rtn = new GetDeviceListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDeviceListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetmLookUpListRp> GetmLookUpListAsync(GetmLookUpListRt pRt) {
            GetmLookUpListRp _rtn = new GetmLookUpListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetmLookUpListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetmLookUpCRMListRp> GetmLookUpCRMListAsync(GetmLookUpListRt pRt) {
            GetmLookUpCRMListRp _rtn = new GetmLookUpCRMListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetmLookUpCRMListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAddressListRp GetAddressList(GetAddressListRt pRt) {
            GetAddressListRp _rtn = new GetAddressListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAddressList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAddressListRp> GetAddressListAsync(GetAddressListRt pRt) {
            GetAddressListRp _rtn = new GetAddressListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAddressListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetAppSIPTelInfoBySIPNumberRp GetAppSIPTelInfoBySIPNumber(GetAppSIPTelInfoBySIPNumberRt pRt) {
            GetAppSIPTelInfoBySIPNumberRp _rtn = new GetAppSIPTelInfoBySIPNumberRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAppSIPTelInfoBySIPNumber(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetUnCompletedApprovedAgentApplicationCountRp> GetUnCompletedApprovedAgentApplicationCountAsync(GetUnCompletedApprovedAgentApplicationCountRt pRt) {
            GetUnCompletedApprovedAgentApplicationCountRp _rtnList = new GetUnCompletedApprovedAgentApplicationCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetUnCompletedApprovedAgentApplicationCountAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetPitRequestCountRp> GetPitRequestCount(GetPitRequestCountRt pRt) {
            GetPitRequestCountRp _rtnList = new GetPitRequestCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetPitRequestCountAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetCFAgentApplicationCountRp> GetCFAgentApplicationCount(GetCFAgentApplicationCountRt pRt) {
            GetCFAgentApplicationCountRp _rtnList = new GetCFAgentApplicationCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetCFAgentApplicationCountAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetTelebetTranFundInRequestCountRp> GetTelebetTranFundInRequestCountAsync(GetTelebetTranFundInRequestCountRt pRt) {
            GetTelebetTranFundInRequestCountRp _rtn = new GetTelebetTranFundInRequestCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranFundInRequestCountAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetTelebetTranListCountRp> GetTelebetTranListCountAsync(GetTelebetTranListCountRt pRt) {
            GetTelebetTranListCountRp _rtn = new GetTelebetTranListCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranListCountAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetALLRollComboRp> GetALLRollCombo() {
            GetALLRollComboRp _rtn = new GetALLRollComboRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetALLRollComboAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetPokerCompanyLstRp GetPokerCompanyLst() {
            GetPokerCompanyLstRp _rtn = new GetPokerCompanyLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerCompanyLst();
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetPokerTranCentreCountRp> GetPokerTranCentreCountAsync(GetPokerTranCentreCountRt pRt) {
            GetPokerTranCentreCountRp _rtn = new GetPokerTranCentreCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTranCentreCountAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetRemittanceTranExchangeCountRp> GetRemittanceTranExchangeCount(GetRemittanceTranExchangeCountRt pRt) {
            GetRemittanceTranExchangeCountRp _rtnList = new GetRemittanceTranExchangeCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetRemittanceTranExchangeCountAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetHoldChipTranCountRp> GetHoldChipTranCount(GetHoldChipTranCountRt pRt) {
            GetHoldChipTranCountRp _rtn = new GetHoldChipTranCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHoldChipTranCountAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetSMSDisplayTypeListRp GetSMSDisplayTypeList() {
            GetSMSDisplayTypeListRp _rtn;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSMSDisplayTypeList();
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCashTransferRefundCountRp> GetCashTransferRefundCountAsync(GetCashTransferRefundCountRt pRt) {
            GetCashTransferRefundCountRp _rtn = new GetCashTransferRefundCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCashTransferRefundCountAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetUpdateEndPointRp GetUpdateEndPoint(GetUpdateEndPointRt pRt) {
            GetUpdateEndPointRp _rtn = new GetUpdateEndPointRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUpdateEndPoint(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetAgentCNameRp GetAgentCName(GetAgentCNameRt pRt) {
            GetAgentCNameRp _rtn;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentCName(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public SetQRCodeInfoRp SetQRCodeInfo(SetQRCodeInfoRt pRt) {
            SetQRCodeInfoRp _rtn;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetQRCodeInfo(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetIRAgentApplicationCountRp> GetIRAgentApplicationCount(GetIRAgentApplicationCountRt pRt) {
            GetIRAgentApplicationCountRp _rtnList = new GetIRAgentApplicationCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.GetIRAgentApplicationCountAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        #region SUNAPPS
        public string SUNAPPS_GetQRCodeData(string pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.SUNAPPS_GetQRCodeData(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public SetQRCodeRp SetPitRequestAction_QRCode(SetQRCodeRt pRt) {
            SetQRCodeRp _rtn;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPitRequestAction_QRCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }
        #endregion



        #region financeapps

        public GetFinanceAppsLivePitRequestContentRp GetFinanceAppsLivePitRequestContent(GetFinanceAppsLivePitRequestContentRt pRt) {
            GetFinanceAppsLivePitRequestContentRp _rtn = new GetFinanceAppsLivePitRequestContentRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetFinanceAppsLivePitRequestContent(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }


        #endregion
    }
}
