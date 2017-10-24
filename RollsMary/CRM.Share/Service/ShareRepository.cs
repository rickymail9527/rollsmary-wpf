using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.ServiceModel;
using System.Threading.Tasks;

namespace CRM.Share.Service {
    public class ShareRepository : IShareRepository {

        private ShareServiceClient CreateClient() {
            WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            _certBaseBinding.Security.Message.EstablishSecurityContext = false;
            ShareServiceClient _client = new ShareServiceClient(_certBaseBinding, ConnectionSet.CRM_ShareEndpointAddress);
            Acs.Gz.ServiceModel.Proxy<ShareService.IShareService>.Configure(_client);
            return _client;
        }

        #region ExpenseType
        public async Task<GetExpenseType_ShareRp> GetExpenseTypeAsync(GetExpenseType_ShareRt GetExpenseTypeRt) {
            GetExpenseType_ShareRp _rtn = new GetExpenseType_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetExpenseTypeAsync(GetExpenseTypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetExpenseType_ShareRp GetExpenseType(GetExpenseType_ShareRt GetExpenseTypeRt) {
            GetExpenseType_ShareRp _rtn = new GetExpenseType_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetExpenseType(GetExpenseTypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region ExpenseSubtype
        public async Task<GetExpenseSubType_ShareRp> GetExpenseSubtypeAsync(GetExpenseSubtype_ShareRt GetExpenseSubtypeRt) {
            GetExpenseSubType_ShareRp _rtn = new GetExpenseSubType_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetExpenseSubtypeAsync(GetExpenseSubtypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetExpenseSubType_ShareRp GetExpenseSubtype(GetExpenseSubtype_ShareRt GetExpenseSubtypeRt) {
            GetExpenseSubType_ShareRp _rtn = new GetExpenseSubType_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetExpenseSubtype(GetExpenseSubtypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region Route
        public async Task<GetRoute_ShareRp> GetRouteAsync(GetRoute_ShareRt GetRouteRt) {
            GetRoute_ShareRp _rtn = new GetRoute_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRouteAsync(GetRouteRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRoute_ShareRp GetRoute(GetRoute_ShareRt GetRouteRt) {
            GetRoute_ShareRp _rtn = new GetRoute_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRoute(GetRouteRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Person
        public async Task<GetPerson_ShareRp> GetPersonAsync(GetPerson_ShareRt GetPersonRt) {
            GetPerson_ShareRp _rtn = new GetPerson_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPersonAsync(GetPersonRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPerson_ShareRp GetPerson(GetPerson_ShareRt GetPersonRt) {
            GetPerson_ShareRp _rtn = new GetPerson_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPerson(GetPersonRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetPersonAuth_ShareRp> GetPeronAuthAsync(GetPerson_ShareRt getPersonRt) {
            GetPersonAuth_ShareRp _rtn = new GetPersonAuth_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPeronAuthAsync(getPersonRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPersonAuth_ShareRp GetPeronAuth(GetPerson_ShareRt getPersonRt) {
            GetPersonAuth_ShareRp _rtn = new GetPersonAuth_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPeronAuth(getPersonRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPersonList_ShareRp> GetPersonListAsync() {
            GetPersonList_ShareRp _rtn = new GetPersonList_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPersonListAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPersonList_ShareRp GetPersonList() {
            GetPersonList_ShareRp _rtn = new GetPersonList_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPersonList();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region PersonTravelDoc
        public async Task<GetPersonTravelDoc_ShareRp> GetPersonTravelDocAsync(GetPersonTravelDoc_ShareRt GetPersonTravelDocRt) {
            GetPersonTravelDoc_ShareRp _rtn = new GetPersonTravelDoc_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPersonTravelDocAsync(GetPersonTravelDocRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region TicketCollectionPoint
        public async Task<GetTicketCollectionPoint_ShareRp> GetTicketCollectionPointAsync(GetTicketCollectionPoint_ShareRt GetTicketCollectionPointRt) {
            GetTicketCollectionPoint_ShareRp _rtn = new GetTicketCollectionPoint_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTicketCollectionPointAsync(GetTicketCollectionPointRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTicketCollectionPoint_ShareRp GetTicketCollectionPoint(GetTicketCollectionPoint_ShareRt GetTicketCollectionPointRt) {
            GetTicketCollectionPoint_ShareRp _rtn = new GetTicketCollectionPoint_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTicketCollectionPoint(GetTicketCollectionPointRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region Voucher
        public async Task<GetVoucher_ShareRp> GetVoucherAsync(GetVoucher_ShareRt GetVoucherRt) {
            GetVoucher_ShareRp _rtn = new GetVoucher_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVoucherAsync(GetVoucherRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetVoucher_ShareRp SetVoucher(SetVoucher_ShareRt pRt, ActionType pType) {
            SetVoucher_ShareRp _rtn = new SetVoucher_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetVoucher(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Company Line Grp
        public async Task<GetCmpLineGrp_ShareRp> GetCmpLineGrpAsync() {
            GetCmpLineGrp_ShareRp _rtn = new GetCmpLineGrp_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCmpyLineGrpAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCmpLineGrp_ShareRp GetCmpLineGrp() {
            GetCmpLineGrp_ShareRp _rtn = new GetCmpLineGrp_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCmpyLineGrp();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region mUSER
        public GetMUsr_ById_ShareRp GetMUsr_ById(GetMUsr_ById_ShareRt pRt) {
            GetMUsr_ById_ShareRp _rtn = new GetMUsr_ById_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetMUsr_ById(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMUsr_ById_ShareRp> GetMUsr_ByIdAsync(GetMUsr_ById_ShareRt pRt) {
            GetMUsr_ById_ShareRp _rtn = new GetMUsr_ById_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetMUsr_ById(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Get Agent/Auth List
        public GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt) {
            GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp _rtn = new GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentAuthList_ByAgentCodeInForPassenger(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetDeptFollowUser_ShareRp GetDeptFollowUsers(GetDeptFollowUser_ShareRt pRt) {
            GetDeptFollowUser_ShareRp _rtn = new GetDeptFollowUser_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetDeptFollowUsers(pRt);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }


        public async Task<GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp> GetAgentAuthList_ByAgentCodeInForPassengerAsync(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt) {
            GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp _rtn = new GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentAuthList_ByAgentCodeInForPassengerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region Hotel
        public async Task<GetHotel_ShareRp> GetHotelAsync(GetHotel_ShareRt GetHotelRt) {
            GetHotel_ShareRp _rtn = new GetHotel_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelAsync(GetHotelRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotel_ShareRp GetHotel(GetHotel_ShareRt GetHotelRt) {
            GetHotel_ShareRp _rtn = new GetHotel_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotel(GetHotelRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region HotelRoom
        public async Task<GetHotelRoom_ShareRp> GetHotelRoomAsync(GetHotelRoom_ShareRt GetHotelRoomRt) {
            GetHotelRoom_ShareRp _rtn = new GetHotelRoom_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelRoomAsync(GetHotelRoomRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelRoom_ShareRp GetHotelRoom(GetHotelRoom_ShareRt GetHotelRoomRt) {
            GetHotelRoom_ShareRp _rtn = new GetHotelRoom_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelRoom(GetHotelRoomRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region RoomAllotment
        public async Task<GetRoomAllotment_ShareRp> GetRoomAllotmentAsync(GetRoomAllotment_ShareRt GetRoomAllotmentRt) {
            GetRoomAllotment_ShareRp _rtn = new GetRoomAllotment_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRoomAllotmentAsync(GetRoomAllotmentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRoomAllotment_ShareRp GetRoomAllotment(GetRoomAllotment_ShareRt GetRoomAllotmentRt) {
            GetRoomAllotment_ShareRp _rtn = new GetRoomAllotment_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRoomAllotment(GetRoomAllotmentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Agent Auth List
        public GetAgentAuthList_AgentCode_ShareRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCode_ShareRt pRt) {
            GetAgentAuthList_AgentCode_ShareRp _rtn = new GetAgentAuthList_AgentCode_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentAuthList_AgentCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentAuthList_ByCName_ShareRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCName_ShareRt pRt) {
            GetAgentAuthList_ByCName_ShareRp _rtn = new GetAgentAuthList_ByCName_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentAuthList_ByCName(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentAuthListDtl_ByAgentCodeIn_ShareRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeIn_ShareRt pRt) {
            GetAgentAuthListDtl_ByAgentCodeIn_ShareRp _rtn = new GetAgentAuthListDtl_ByAgentCodeIn_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentAuthListDtl_ByAgentCodeIn(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public CRM_GetAgentAuthList_ByAgentCode_ShareRp CRM_GetAgentAuthList_ByAgentCode(CRM_GetAgentAuthList_ByAgentCode_ShareRt pRt) {
            CRM_GetAgentAuthList_ByAgentCode_ShareRp _rtn = new CRM_GetAgentAuthList_ByAgentCode_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.CRM_GetAgentAuthList_ByAgentCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Service Counter Dept users
        public GetUsers_ByDept_ShareRp GetUsers_ByDept(GetUsers_ByDept_ShareRt pRt) {
            GetUsers_ByDept_ShareRp _rtn = new GetUsers_ByDept_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUsers_ByDept(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Document
        public SetDocument_ShareRp SetDocument(SetDocument_ShareRt pSetDocumentRt) {
            SetDocument_ShareRp _rtn = new SetDocument_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCRMDocument(pSetDocumentRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<SetDocument_ShareRp> SetDocumentAsync(SetDocument_ShareRt pSetDocumentRt) {
            SetDocument_ShareRp _rtn = new SetDocument_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCRMDocumentAsync(pSetDocumentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetDocumentByRowId_ShareRp GetDocumentByRowID(GetDocumentByRowId_ShareRt pGetDocumentByRowIDRt) {
            GetDocumentByRowId_ShareRp _rtn = new GetDocumentByRowId_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCRMDocumentByRowID(pGetDocumentByRowIDRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Show Ticket Setting
        public async Task<GetShow_ShareRp> GetShowAsync(GetShow_ShareRt GetTicketRt) {
            GetShow_ShareRp _rtn = new GetShow_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShowAsync(GetTicketRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetShow_ShareRp GetShow(GetShow_ShareRt GetTicketRt) {
            GetShow_ShareRp _rtn = new GetShow_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetShow(GetTicketRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Shift Details
        public async Task<GetShiftDetails_ShareRp> GetShiftDetailsAsync(GetShiftDetails_ShareRt GetShiftDetailsRt) {
            GetShiftDetails_ShareRp _rtn = new GetShiftDetails_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShiftDetailsAsync(GetShiftDetailsRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region Passenger Details Common       
        public async Task<GetPassengerDetailsByBookingId_ShareRp> GetPassengerDetailsIdAsync(GetPassengerDetailsByBookingId_ShareRt GetPassengerDetailsByBookingIdRt) {
            GetPassengerDetailsByBookingId_ShareRp _rtn = new GetPassengerDetailsByBookingId_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPassengerDetailsByBookingIdAsync(GetPassengerDetailsByBookingIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPassengerDetailsByBookingId_ShareRp GetPassengerDetailsId(GetPassengerDetailsByBookingId_ShareRt GetPassengerDetailsByBookingIdRt) {
            GetPassengerDetailsByBookingId_ShareRp _rtn = new GetPassengerDetailsByBookingId_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPassengerDetailsByBookingId(GetPassengerDetailsByBookingIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPassengerDetailListByType_ShareRp GetPassengerDetailListByType(GetPassengerDetailListByType_ShareRt GetPassengerDetailListByTypeRt) {
            GetPassengerDetailListByType_ShareRp _rtn = new GetPassengerDetailListByType_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPassengerDetailListByType(GetPassengerDetailListByTypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPassengerDetailListByType_ShareRp> GetPassengerDetailListByTypeAsync(GetPassengerDetailListByType_ShareRt GetPassengerDetailListByTypeRt) {
            GetPassengerDetailListByType_ShareRp _rtn = new GetPassengerDetailListByType_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPassengerDetailListByTypeAsync(GetPassengerDetailListByTypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Uc Task Sheet 工作日誌
        public GetTaskSheetLst_Base_ShareRp GetTaskSheetLst_Base(GetTaskSheetLst_Base_ShareRt GetTaskSheetLst_BaseRt) {
            GetTaskSheetLst_Base_ShareRp _rtn = new GetTaskSheetLst_Base_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTaskSheetLst_Base(GetTaskSheetLst_BaseRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetTaskSheetLst_Base_ShareRp> GetTaskSheetLst_BaseAsync(GetTaskSheetLst_Base_ShareRt GetTaskSheetLst_BaseRt) {
            GetTaskSheetLst_Base_ShareRp _rtn = new GetTaskSheetLst_Base_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTaskSheetLst_BaseAsync(GetTaskSheetLst_BaseRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetTaskSheetType_ShareRp GetTaskSheetType(GetTaskSheetType_ShareRt pRt) {
            GetTaskSheetType_ShareRp _rp = new GetTaskSheetType_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.GetTaskSheetType(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetTaskSheetType_ShareRp> GetTaskSheetTypeAsync(GetTaskSheetType_ShareRt pRt) {
            GetTaskSheetType_ShareRp _rp = new GetTaskSheetType_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetTaskSheetTypeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }
        #endregion

        #region
        public GetTaskSheetTypeLst_ShareRp GetTaskSheetTypeLst(GetTaskSheetTypeLst_ShareRt GetTaskSheetTypeLstRt) {
            GetTaskSheetTypeLst_ShareRp _rtn = new GetTaskSheetTypeLst_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTaskSheetTypeLst(GetTaskSheetTypeLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetTaskSheetTypeLst_ShareRp> GetTaskSheetTypeLstAsync(GetTaskSheetTypeLst_ShareRt GetTaskSheetTypeLstRt) {
            GetTaskSheetTypeLst_ShareRp _rtn = new GetTaskSheetTypeLst_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTaskSheetTypeLstAsync(GetTaskSheetTypeLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetTaskSheet_ShareRp SetTaskSheet(SetTaskSheet_ShareRt SetTaskSheet_ShareRt, ActionType pType) {
            SetTaskSheet_ShareRp _rtn = new SetTaskSheet_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTaskSheet(SetTaskSheet_ShareRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<SetTaskSheet_ShareRp> SetTaskSheetAsync(SetTaskSheet_ShareRt SetTaskSheet_ShareRt, ActionType pType) {
            SetTaskSheet_ShareRp _rtn = new SetTaskSheet_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTaskSheetAsync(SetTaskSheet_ShareRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetTaskSheet_ShareRp GetTaskSheet(GetTaskSheet_ShareRt GetTaskSheetRt) {
            GetTaskSheet_ShareRp _rtn = new GetTaskSheet_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTaskSheet(GetTaskSheetRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTaskSheet_ShareRp> GetTaskSheetAsync(GetTaskSheet_ShareRt GetTaskSheetRt) {
            GetTaskSheet_ShareRp _rtn = new GetTaskSheet_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTaskSheetAsync(GetTaskSheetRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion        

        #region Restaurant Setting

        public GetRestaurantSettingByName_ShareRp GetRestaurantSettingByName(GetRestaurantSettingByName_ShareRt GetRestaurantSettingByNameRt) {
            GetRestaurantSettingByName_ShareRp _rtn = new GetRestaurantSettingByName_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRestaurantSettingByName(GetRestaurantSettingByNameRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRestaurantSettings_ShareRp GetRestaurantSetting(GetRestaurantSettings_ShareRt pGetRestaurantSettingsRt) {
            GetRestaurantSettings_ShareRp _rtn = new GetRestaurantSettings_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRestaurantSettings(pGetRestaurantSettingsRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRestaurantSettings_ShareRp> GetRestaurantSettingAsync(GetRestaurantSettings_ShareRt pGetRestaurantSettingsRt) {
            GetRestaurantSettings_ShareRp _rtn = new GetRestaurantSettings_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRestaurantSettingsAsync(pGetRestaurantSettingsRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Travel Package

        public GetTravelPackageList_ShareRp GetTravelPackageList(GetTravelPackageList_ShareRt pRt) {
            GetTravelPackageList_ShareRp _rtn = new GetTravelPackageList_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTravelPackageList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region SMS History
        public GetSMSHistory_ShareRp GetSMSHistory(GetSMSHistory_ShareRt pRt) {
            GetSMSHistory_ShareRp _rtn = new GetSMSHistory_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSMSHistory(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region SMS Template By Prefix
        public GetSMSTemplateByPrefix_ShareRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefix_ShareRt pRt) {
            GetSMSTemplateByPrefix_ShareRp _rtn = new GetSMSTemplateByPrefix_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSMSTemplateByPrefix(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Agent SMS Preference
        public GetAgentSMSPreferenceRp GetAgentSMSPreference(GetAgentSMSPreferenceRt pRt) {
            GetAgentSMSPreferenceRp _rtn = new GetAgentSMSPreferenceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentSMSPreference(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Spa

        public GetSpaList_ShareRp GetSpaList(GetSpaList_ShareRt pGetSpaListRt) {
            GetSpaList_ShareRp _rtn = new GetSpaList_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSpaList(pGetSpaListRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region Event Code
        public async Task<GetEventCodeList_ShareRp> GetEventCodeListAsync(GetEventCodeList_ShareRt pRt) {
            GetEventCodeList_ShareRp _rtn = new GetEventCodeList_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEventCodeListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetEventCodeList_ShareRp GetEventCodeList(GetEventCodeList_ShareRt pRt) {
            GetEventCodeList_ShareRp _rtn = new GetEventCodeList_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetEventCodeList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region UcDocument
        public GetDocumentByRefTable_ShareRp GetDocumentByRefTable(GetDocumentByRefTable_ShareRt pRt) {
            GetDocumentByRefTable_ShareRp _rtn = new GetDocumentByRefTable_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetDocumentByRefTable(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDocumentByRefTable_ShareRp> GetDocumentByRefTableAsync(GetDocumentByRefTable_ShareRt pRt) {
            GetDocumentByRefTable_ShareRp _rtn = new GetDocumentByRefTable_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByRefTableAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion


        #region Travel Agency
        public async Task<GetTravelAgencyListForShare_ShareRp> GetTravelAgencyListForShareAsync(GetTravelAgencyList_ShareRt pRt) {
            GetTravelAgencyListForShare_ShareRp _rtn = new GetTravelAgencyListForShare_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTravelAgencyListForShareAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetTravelAgencyListForShare_ShareRp GetTravelAgencyListForShare(GetTravelAgencyList_ShareRt pRt) {
            GetTravelAgencyListForShare_ShareRp _rtn = new GetTravelAgencyListForShare_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTravelAgencyListForShare(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Complaint
        public GetCompByUser_ShareRp GetCompByUser(GetCompByUser_ShareRt pGetCompByUserRt) {
            GetCompByUser_ShareRp _rtn = new GetCompByUser_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCompByUser(pGetCompByUserRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region 不達標記錄

        public GetUnqualifiedLstRp GetUnqualifiedLst(GetUnqualifiedLstRt pRt) {
            GetUnqualifiedLstRp _rtn = new GetUnqualifiedLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUnqualifiedLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUnqualifiedLstRp> GetUnqualifiedLstAsync(GetUnqualifiedLstRt pRt) {
            GetUnqualifiedLstRp _rtn = new GetUnqualifiedLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUnqualifiedLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetUnqualifiedRp GetUnqualified(GetUnqualifiedRt pRt) {
            GetUnqualifiedRp _rtn = new GetUnqualifiedRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUnqualified(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUnqualifiedRp> GetUnqualifiedAsync(GetUnqualifiedRt pRt) {
            GetUnqualifiedRp _rtn = new GetUnqualifiedRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUnqualifiedAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetUnqualifiedRp SetUnqualified(SetUnqualifiedRt pRt) {
            SetUnqualifiedRp _rtn = new SetUnqualifiedRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetUnqualified(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetUnqualifiedRp> SetUnqualifiedAsync(SetUnqualifiedRt pRt) {
            SetUnqualifiedRp _rtn = new SetUnqualifiedRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUnqualifiedAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Custom Query
        public GetCustomQuery_ShareRp GetCustomQuery(GetCustomQuery_ShareRt pRt) {
            GetCustomQuery_ShareRp _rtn = new GetCustomQuery_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCustomQuery(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetCustomQueryLst_ShareRp GetCustomQueryLst(GetCustomQueryLst_ShareRt pRt) {
            GetCustomQueryLst_ShareRp _rtn = new GetCustomQueryLst_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCustomQueryLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public SetCustomQuery_ShareRp SetCustomQuery(SetCustomQuery_ShareRt pRt) {
            SetCustomQuery_ShareRp _rtn = new SetCustomQuery_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCustomQuery(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetCustomQueryColumn_ShareRp GetCustomQueryColumn(GetCustomQueryColumn_ShareRt pRt) {
            GetCustomQueryColumn_ShareRp _rtn = new GetCustomQueryColumn_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCustomQueryColumn(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetCustomQueryColumnLst_ShareRp GetCustomQueryColumnLst(GetCustomQueryColumnLst_ShareRt pRt) {
            GetCustomQueryColumnLst_ShareRp _rtn = new GetCustomQueryColumnLst_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCustomQueryColumnLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public SetCustomQueryColumn_ShareRp SetCustomQueryColumn(SetCustomQueryColumn_ShareRt pRt) {
            SetCustomQueryColumn_ShareRp _rtn = new SetCustomQueryColumn_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCustomQueryColumn(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetCustomQueryFilter_ShareRp GetCustomQueryFilter(GetCustomQueryFilter_ShareRt pRt) {
            GetCustomQueryFilter_ShareRp _rtn = new GetCustomQueryFilter_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCustomQueryFilter(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetCustomQueryFilterLst_ShareRp GetCustomQueryFilterLst(GetCustomQueryFilterLst_ShareRt pRt) {
            GetCustomQueryFilterLst_ShareRp _rtn = new GetCustomQueryFilterLst_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCustomQueryFilterLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public SetCustomQueryFilter_ShareRp SetCustomQueryFilter(SetCustomQueryFilter_ShareRt pRt) {
            SetCustomQueryFilter_ShareRp _rtn = new SetCustomQueryFilter_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCustomQueryFilter(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetCustomQueryLstByTargetGroup_ShareRp GetCustomQueryLstByTargetGroup(GetCustomQueryLstByTargetGroup_ShareRt pRt) {
            GetCustomQueryLstByTargetGroup_ShareRp _rtn = new GetCustomQueryLstByTargetGroup_ShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCustomQueryLstByTargetGroup(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Booking Related Expenses Transaction
        public async Task<GetBookingRelatedExpTranLstRp> GetBookingRelatedExpTranLstAsync(GetBookingRelatedExpTranLstRt pRt) {
            GetBookingRelatedExpTranLstRp _rtn = new GetBookingRelatedExpTranLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingRelatedExpTranLstAsync(pRt);

                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Booking
        public GetBooking_ShareRp GetBooking(GetBooking_ShareRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetBooking(pRt);
            }
        }

        public GetRoomBookingDetails_ShareRp GetRoomBookingDetails(GetRoomBookingDetails_ShareRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetRoomBookingDetails(pRt);
            }
        }

        public GetHotelRequestByRid_ShareRp GetHotelRequestByRid(GetHotelRequestByRid_ShareRt pRt) {
            using (var client = CreateClient()) {
                return client.GetHotelRequestByRid(pRt);
            }
        }
        #endregion

        #region get static AirportList
        public GetAirportListForShareRp GetAirportList(GetAirportListForShareRt pRt) {
            GetAirportListForShareRp _rtn = new GetAirportListForShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAirportList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion
    }
}


