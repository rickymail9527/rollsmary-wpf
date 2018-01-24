using CRM.Master.MasterService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Threading.Tasks;

namespace CRM.Master.Service {
    public class MasterRepository : IMasterRepository {

        private MasterServiceClient CreateClient() {
            //WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            //_certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            //_certBaseBinding.Security.Message.EstablishSecurityContext = false;
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            MasterServiceClient _client = new MasterServiceClient(_certBaseBinding, ConnectionSet.CRM_MasterEndpointAddress);
            //Acs.Gz.ServiceModel.Proxy<MasterService.IMasterService>.Configure(_client);
            //MasterServiceClient _client = new MasterServiceClient(SysInfo.WCF_BINDING);
            RollsMary.Share.Utils.ConfigureCustomBinding<IMasterService>(_client);
            return _client;
        }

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


        public async Task<SetTeamMemberRp> SetTeamMember(SetTeamMemberRt pRt, ActionType pType) {
            SetTeamMemberRp _rtn = new SetTeamMemberRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTeamMemberAsync(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region 證件簽發地管理
        SetPassportIssuedCountryRp IMasterRepository.SetPassportIssuedCountry(SetPassportIssuedCountryRt pRt, ActionType pType) {
            SetPassportIssuedCountryRp _rtn = new SetPassportIssuedCountryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPassportIssuedCountry(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region ParentChild        
        public SetParentChildRp SetParentChild(SetParentChildRt pRt, ActionType pType) {
            SetParentChildRp _rtn = new SetParentChildRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetParentChild(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region ServiceCounter
        public ActionStrCounterRp ActionServiceCounter(ActionStrCounterRt pRt, ActionType pType) {
            ActionStrCounterRp _rtn = new ActionStrCounterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionServiceCounter(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetServiceCounterRp> GetServiceCounterAsync(GetServiceCounterRt GetServiceCounterRt) {
            GetServiceCounterRp _rtn = new GetServiceCounterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetServiceCounterAsync(GetServiceCounterRt, LoginInfo.wUsrSysLang);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetServiceCounterRp GetServiceCounter(GetServiceCounterRt GetServiceCounterRt) {
            GetServiceCounterRp _rtn = new GetServiceCounterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetServiceCounter(GetServiceCounterRt, LoginInfo.wUsrSysLang);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetServiceCounterRp SetServiceCounter(SetServiceCounterRt pRt, ActionType pType) {
            SetServiceCounterRp _rtn = new SetServiceCounterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetServiceCounter(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Lookup
        public GetLookupByLangCdRp GetLookupByLangCd(GetCounterRt GetCounterRt) {
            GetLookupByLangCdRp _rtn = new GetLookupByLangCdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetLookupByLangCd(GetCounterRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetLookUpRp> GetLookUpAsync(GetLookUpRt GetLookUpRt) {
            GetLookUpRp _rtn = new GetLookUpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetLookUpAsync(GetLookUpRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetLookUpRp SetLookUp(SetLookUpRt pRt, ActionType pType) {
            SetLookUpRp _rtn = new SetLookUpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetLookUp(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetLookupTypeRp GetLookupType() {
            GetLookupTypeRp _rtn = new GetLookupTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetLookupType();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region ExpenseType           
        public SetExpenseTypeRp SetExpenseType(SetExpenseTypeRt pRt, ActionType pType) {
            SetExpenseTypeRp _rtn = new SetExpenseTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetExpenseType(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region ServiceCounterContact
        public async Task<GetServiceCounterContactRp> GetServiceCounterContactAsync(GetServiceCounterContactRt GetServiceCounterContactRt) {
            GetServiceCounterContactRp _rtn = new GetServiceCounterContactRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetServiceCounterContactAsync(GetServiceCounterContactRt, LoginInfo.wUsrSysLang);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetServiceCounterContactRp GetServiceCounterContact(GetServiceCounterContactRt GetServiceCounterContactRt) {
            GetServiceCounterContactRp _rtn = new GetServiceCounterContactRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetServiceCounterContact(GetServiceCounterContactRt, LoginInfo.wUsrSysLang);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region Route     
        public SetRouteRp SetRoute(SetRouteRt pRt, ActionType pType) {
            SetRouteRp _rtn = new SetRouteRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetRoute(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetRouteRp> GetRouteAsync(GetRouteRt GetRouteRt) {
            GetRouteRp _rtn = new GetRouteRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRouteAsync(GetRouteRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRouteRp GetRoute(GetRouteRt GetRouteRt) {
            GetRouteRp _rtn = new GetRouteRp();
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

        #region Department Team
        public async Task<GetDepartmentTeamRp> GetDepartmentTeamAsync(GetDepartmentTeamRt GetDepartmentTeamRt) {
            GetDepartmentTeamRp _rtn = new GetDepartmentTeamRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDepartmentTeamAsync(GetDepartmentTeamRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetDepartmentTeamRp SetDepartmentTeam(SetDepartmentTeamRt pRt, ActionType pType) {
            SetDepartmentTeamRp _rtn = new SetDepartmentTeamRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetDepartmentTeam(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Department Team

        #region TravelAgency
        public async Task<GetTravelAgencyRp> GetTravelAgencyAsync(GetTravelAgencyRt GetTravelAgencyRt) {
            GetTravelAgencyRp _rtn = new GetTravelAgencyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTravelAgencyAsync(GetTravelAgencyRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt pRt, ActionType pType) {
            SetTravelAgencyRp _rtn = new SetTravelAgencyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTravelAgency(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region TicketCollectionPoint        

        public SetTicketCollectionPointRp SetTicketCollectionPoint(SetTicketCollectionPointRt pRt, ActionType pType) {
            SetTicketCollectionPointRp _rtn = new SetTicketCollectionPointRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTicketCollectionPoint(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTicketCollectionPointRp> GetTicketCollectionPointAsync(GetTicketCollectionPointRt GetTicketCollectionPointRt) {
            GetTicketCollectionPointRp _rtn = new GetTicketCollectionPointRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTicketCollectionPointAsync(GetTicketCollectionPointRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt GetTicketCollectionPointRt) {
            GetTicketCollectionPointRp _rtn = new GetTicketCollectionPointRp();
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

        #region Person       
        public SetPersonRp SetPerson(SetPersonRt pRt, ActionType pType) {
            SetPersonRp _rtn = new SetPersonRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPerson(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region Person
        public async Task<GetPersonRp> GetPersonAsync(GetPersonRt GetPersonRt) {
            GetPersonRp _rtn = new GetPersonRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPersonAsync(GetPersonRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPersonRp GetPerson(GetPersonRt GetPersonRt) {
            GetPersonRp _rtn = new GetPersonRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPerson(GetPersonRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetPersonAuthRp> GetPeronAuthAsync(GetPersonRt getPersonRt) {
            GetPersonAuthRp _rtn = new GetPersonAuthRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPeronAuthAsync(getPersonRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPersonAuthRp GetPeronAuth(GetPersonRt getPersonRt) {
            GetPersonAuthRp _rtn = new GetPersonAuthRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPeronAuth(getPersonRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //public async Task<GetPersonListRp> GetPersonListAsync() {
        //    GetPersonListRp _rtn = new GetPersonListRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetPersonListAsync();
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        #endregion


        #endregion
        #region Service Counter Log
        public async Task<GetServiceCounterLogLstRp> GetServiceCounterLogLstAsync(GetServiceCounterLogLstRt GetPersonRt, string wUsrSysLang) {
            GetServiceCounterLogLstRp _rtn = new GetServiceCounterLogLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetServiceCounterLogLstAsync(GetPersonRt, wUsrSysLang);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetServiceCounterLogDtRp> GetServiceCounterLogDtAsync(GetServiceCounterLogDtRt GetPersonRt, string wUsrSysLang) {
            GetServiceCounterLogDtRp _rtn = new GetServiceCounterLogDtRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetServiceCounterLogDtAsync(GetPersonRt, wUsrSysLang);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region PersonTravelDoc      
        public SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType pType) {
            SetPersonTravelDocRp _rtn = new SetPersonTravelDocRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPersonTravelDoc(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region ExpenseSubtype      
        public SetExpenseSubtypeRp SetExpenseSubtype(SetExpenseSubtypeRt pRt, ActionType pType) {
            SetExpenseSubtypeRp _rtn = new SetExpenseSubtypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetExpenseSubtype(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetExpenseTypeRp> GetExpenseTypeAsync(GetExpenseTypeRt GetExpenseTypeRt) {
            GetExpenseTypeRp _rtn = new GetExpenseTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetExpenseTypeAsync(GetExpenseTypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetExpenseTypeRp GetExpenseType(GetExpenseTypeRt GetExpenseTypeRt) {
            GetExpenseTypeRp _rtn = new GetExpenseTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetExpenseType(GetExpenseTypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetExpenseSubtypeRp> GetExpenseSubtypeAsync(GetExpenseSubtypeRt GetExpenseSubtypeRt) {
            GetExpenseSubtypeRp _rtn = new GetExpenseSubtypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetExpenseSubtypeAsync(GetExpenseSubtypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetExpenseSubtypeRp GetExpenseSubtype(GetExpenseSubtypeRt GetExpenseSubtypeRt) {
            GetExpenseSubtypeRp _rtn = new GetExpenseSubtypeRp();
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

        #region RouteTicket
        public async Task<GetRouteTicketRp> GetRouteTicketAsync(GetRouteTicketRt GetRouteTicketRt) {
            GetRouteTicketRp _rtn = new GetRouteTicketRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRouteTicketAsync(GetRouteTicketRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRouteTicketRp GetRouteTicket(GetRouteTicketRt GetRouteTicketRt) {
            GetRouteTicketRp _rtn = new GetRouteTicketRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRouteTicket(GetRouteTicketRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetRouteTicketRp SetRouteTicket(SetRouteTicketRt pRt, ActionType pType) {
            SetRouteTicketRp _rtn = new SetRouteTicketRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetRouteTicket(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Airport
        public async Task<GetAirportRp> GetAirportAsync(GetAirportRt GetAirportRt) {
            GetAirportRp _rtn = new GetAirportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAirportAsync(GetAirportRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetAirportRp SetAirport(SetAirportRt pRt, ActionType pType) {
            SetAirportRp _rtn = new SetAirportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAirport(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region Hotel       
        public SetHotelRp SetHotel(SetHotelRt pRt, ActionType pType) {
            SetHotelRp _rtn = new SetHotelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetHotel(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region HotelRoom        
        public SetHotelRoomRp SetHotelRoom(SetHotelRoomRt pRt, ActionType pType) {
            SetHotelRoomRp _rtn = new SetHotelRoomRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetHotelRoom(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetHotelRoomRp> GetHotelRoomAsync(GetHotelRoomRt GetHotelRoomRt) {
            GetHotelRoomRp _rtn = new GetHotelRoomRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelRoomAsync(GetHotelRoomRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelRoomRp GetHotelRoom(GetHotelRoomRt GetHotelRoomRt) {
            GetHotelRoomRp _rtn = new GetHotelRoomRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelRoom(GetHotelRoomRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetHotelRp> GetHotelAsync(GetHotelRt GetHotelRt) {
            GetHotelRp _rtn = new GetHotelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelAsync(GetHotelRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelRp GetHotel(GetHotelRt GetHotelRt) {
            GetHotelRp _rtn = new GetHotelRp();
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

        #region RoomAllotment     
        public ActionRoomAllotRp ActionRoomAllotment(ActionRoomAllotRt pRt, ActionType pType) {
            ActionRoomAllotRp _rtn = new ActionRoomAllotRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionRoomAllotment(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRoomAllotmentRp> GetRoomAllotmentAsync(GetRoomAllotmentRt GetRoomAllotmentRt) {
            GetRoomAllotmentRp _rtn = new GetRoomAllotmentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRoomAllotmentAsync(GetRoomAllotmentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRoomAllotmentRp GetRoomAllotment(GetRoomAllotmentRt GetRoomAllotmentRt) {
            GetRoomAllotmentRp _rtn = new GetRoomAllotmentRp();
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

        #region RoomAllotmentQuantity        
        public ActionAllotHotelRp ActionAllotmentHotel(ActionAllotmentHotelRt pRt, ActionType pType) {
            ActionAllotHotelRp _rtn = new ActionAllotHotelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionAllotmentHotel(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion   

        #region HotelRoomPricing
        public async Task<GetHotelRoomPricingRp> GetHotelRoomPricingAsync(GetHotelRoomPricingRt GetHotelRoomPricingRt) {
            GetHotelRoomPricingRp _rtn = new GetHotelRoomPricingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelRoomPricingAsync(GetHotelRoomPricingRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelRoomPricingRp GetHotelRoomPricing(GetHotelRoomPricingRt GetHotelRoomPricingRt) {
            GetHotelRoomPricingRp _rtn = new GetHotelRoomPricingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelRoomPricing(GetHotelRoomPricingRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetHotelRoomPricingRp SetHotelRoomPricing(SetHotelRoomPricingRt pRt, ActionType pType) {
            SetHotelRoomPricingRp _rtn = new SetHotelRoomPricingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetHotelRoomPricing(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region ActionClientSettings
        public ActionClientSettingRp ActionClientSettings(ActionClientSettingRt pRt, ActionType pType) {
            ActionClientSettingRp _rtn = new ActionClientSettingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionClientSettings(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region TaskSheetType
        public MasterService.GetTaskSheetTypeLstRp GetTaskSheetTypeLst(MasterService.GetTaskSheetTypeLstRt pRt) {
            MasterService.GetTaskSheetTypeLstRp _rp = new MasterService.GetTaskSheetTypeLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.GetTaskSheetTypeLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<MasterService.GetTaskSheetTypeLstRp> GetTaskSheetTypeLstAsync(MasterService.GetTaskSheetTypeLstRt pRt) {
            MasterService.GetTaskSheetTypeLstRp _rp = new MasterService.GetTaskSheetTypeLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetTaskSheetTypeLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public MasterService.GetTaskSheetTypeRp GetTaskSheetType(MasterService.GetTaskSheetTypeRt pRt) {
            MasterService.GetTaskSheetTypeRp _rp = new MasterService.GetTaskSheetTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.GetTaskSheetType(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<MasterService.GetTaskSheetTypeRp> GetTaskSheetTypeAsync(MasterService.GetTaskSheetTypeRt pRt) {
            MasterService.GetTaskSheetTypeRp _rp = new MasterService.GetTaskSheetTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetTaskSheetTypeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }
        public SetTaskSheetTypeRp SetTaskSheetType(SetTaskSheetTypeRt pRt, ActionType pType) {
            SetTaskSheetTypeRp _rp = new SetTaskSheetTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.SetTaskSheetType(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<SetTaskSheetTypeRp> SetTaskSheetTypeAsync(SetTaskSheetTypeRt pRt, ActionType pType) {
            SetTaskSheetTypeRp _rp = new SetTaskSheetTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetTaskSheetTypeAsync(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }
        #endregion

        #region SpaDetails

        public async Task<GetSpaDetailRp> GetSpaDetailAsync(GetSpaDetailRt GetSpaDetailRt) {
            GetSpaDetailRp _rtn = new GetSpaDetailRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSpaDetailAsync(GetSpaDetailRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetSpaDetailRp GetSpaDetail(GetSpaDetailRt GetSpaDetailRt) {
            GetSpaDetailRp _rtn = new GetSpaDetailRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSpaDetail(GetSpaDetailRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetSpaDetailRp SetSpaDetail(SetSpaDetailRt pRt, ActionType pType) {
            SetSpaDetailRp _rtn = new SetSpaDetailRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetSpaDetail(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Shift Setting
        public SetShiftDetailsRp SetShiftDetails(SetShiftDetailsRt pRt, ActionType pType) {
            SetShiftDetailsRp _rtn = new SetShiftDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetShiftDetails(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetShiftDetailsRp> GetShiftDetailsAsync(GetShiftDetailsRt GetShiftDetailsRt) {
            GetShiftDetailsRp _rtn = new GetShiftDetailsRp();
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

        #region Show Ticket
        public SetShowDetailsRp SetShowDetails(SetShowDetailsRt pRt, ActionType pType) {
            SetShowDetailsRp _rtn = new SetShowDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetShowDetails(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetShowTicketPriceRp SetShowTicketPrice(SetShowTicketPriceRt pRt, ActionType pType) {
            SetShowTicketPriceRp _rtn = new SetShowTicketPriceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetShowTicketPrice(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetShowTicketPriceByShowIDRp> GetShowTicketPriceByShowIDAsync(GetShowTicketPriceByShowIDRt GetShowTicketPriceByShowIDRt) {
            GetShowTicketPriceByShowIDRp _rtn = new GetShowTicketPriceByShowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShowTicketPriceByShowIDAsync(GetShowTicketPriceByShowIDRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetShowRp> GetShowAsync(GetShowRt GetTicketRt) {
            GetShowRp _rtn = new GetShowRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShowAsync(GetTicketRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region Shift Handover
        public async Task<GetShiftHandoverRp> GetShiftHandoverAsync(GetShiftHandoverRt GetTicketRt) {
            GetShiftHandoverRp _rtn = new GetShiftHandoverRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShiftHandoverAsync(GetTicketRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetShiftHandoverRp GetShiftHandover(GetShiftHandoverRt GetTicketRt) {
            GetShiftHandoverRp _rtn = new GetShiftHandoverRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetShiftHandover(GetTicketRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetShiftPeriodByDepartmentRp> GetShiftPeriodByDepartmentAsync(GetShiftPeriodByDepartmentRt GetShiftPeriodByDepartmentRt) {
            GetShiftPeriodByDepartmentRp _rtn = new GetShiftPeriodByDepartmentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShiftPeriodByDepartmentAsync(GetShiftPeriodByDepartmentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetShiftPeriodByDepartmentRp GetShiftPeriodByDepartment(GetShiftPeriodByDepartmentRt GetShiftPeriodByDepartmentRt) {
            GetShiftPeriodByDepartmentRp _rtn = new GetShiftPeriodByDepartmentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetShiftPeriodByDepartment(GetShiftPeriodByDepartmentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetShiftHandoverDetailsRp SetShiftHandoverDetails(SetShiftHandoverDetailsRt pRt, ActionType pType) {
            SetShiftHandoverDetailsRp _rtn = new SetShiftHandoverDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetShiftHandoverDetails(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region RestaurantSettings
        public SetRestaurantSettingRp SetRestaurantSetting(SetRestaurantSettingRt pRt, ActionType pType) {
            SetRestaurantSettingRp _rp = new SetRestaurantSettingRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.SetRestaurantSetting(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        #endregion

        #region PreferenceType
        public async Task<GetPreferenceTypeRp> GetPreferenceTypeAsync(GetPreferenceTypeRt GetPreferenceTypeRt) {
            GetPreferenceTypeRp _rtn = new GetPreferenceTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPreferenceTypeAsync(GetPreferenceTypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPreferenceTypeRp GetPreferenceType(GetPreferenceTypeRt GetPreferenceTypeRt) {
            GetPreferenceTypeRp _rtn = new GetPreferenceTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPreferenceType(GetPreferenceTypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region PersonPreference
        public async Task<GetPersonPreferenceRp> GetPersonPreferenceAsync(GetPersonPreferenceRt GetPersonPreferenceRt) {
            GetPersonPreferenceRp _rtn = new GetPersonPreferenceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPersonPreferenceAsync(GetPersonPreferenceRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPersonPreferenceRp GetPersonPreference(GetPersonPreferenceRt GetPersonPreferenceRt) {
            GetPersonPreferenceRp _rtn = new GetPersonPreferenceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPersonPreference(GetPersonPreferenceRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region PersonMemberCard
        public async Task<GetPersonMemberCardRp> GetPersonMemberCardAsync(GetPersonMemberCardRt GetPersonMemberCardRt) {
            GetPersonMemberCardRp _rtn = new GetPersonMemberCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPersonMemberCardAsync(GetPersonMemberCardRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPersonMemberCardRp GetPersonMemberCard(GetPersonMemberCardRt GetPersonMemberCardRt) {
            GetPersonMemberCardRp _rtn = new GetPersonMemberCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPersonMemberCard(GetPersonMemberCardRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region PersonRelationship
        public async Task<GetPersonRelationshipRp> GetPersonRelationshipAsync(GetPersonRelationshipRt GetPersonRelationshipRt) {
            GetPersonRelationshipRp _rtn = new GetPersonRelationshipRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPersonRelationshipAsync(GetPersonRelationshipRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPersonRelationshipRp GetPersonRelationship(GetPersonRelationshipRt GetPersonRelationshipRt) {
            GetPersonRelationshipRp _rtn = new GetPersonRelationshipRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPersonRelationship(GetPersonRelationshipRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPersonAuthByAgentCodeInRp> GetPersonAuthByAgentCodeInAsync(GetPersonAuthByAgentCodeInRt GetPersonAuthByAgentCodeInRt) {
            GetPersonAuthByAgentCodeInRp _rtn = new GetPersonAuthByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPersonAuthByAgentCodeInAsync(GetPersonAuthByAgentCodeInRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region PreferanceSubType
        public async Task<GetPreferenceSubtypeRp> GetPreferenceSubtypeAsync(GetPreferenceSubtypeRt GetPreferenceSubtypeRt) {
            GetPreferenceSubtypeRp _rtn = new GetPreferenceSubtypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPreferenceSubtypeAsync(GetPreferenceSubtypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPreferenceSubtypeRp GetPreferenceSubtype(GetPreferenceSubtypeRt GetPreferenceSubtypeRt) {
            GetPreferenceSubtypeRp _rtn = new GetPreferenceSubtypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPreferenceSubtype(GetPreferenceSubtypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region RoomAllotmentServiceCounter

        public async Task<GetRoomAllotmentServiceCounterRp> GetRoomAllotmentServiceCounterAsync(GetRoomAllotmentServiceCounterRt GetRoomAllotmentServiceCounterRt) {
            GetRoomAllotmentServiceCounterRp _rtn = new GetRoomAllotmentServiceCounterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRoomAllotmentServiceCounterAsync(GetRoomAllotmentServiceCounterRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region RoomAllotmentQuantity
        //public async Task<GetRoomAllotmentQuantityRp> GetRoomAllotmentQuantityAsync(GetRoomAllotmentQuantityRt GetRoomAllotmentQuantityRt)
        public async Task<GetAllotmentHotelRp> GetAllotmentHotelAsync(GetAllotmentHotelRt GetAllotmentHotelRt) {
            GetAllotmentHotelRp _rtn = new GetAllotmentHotelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAllotmentHotelAsync(GetAllotmentHotelRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAllotmentHotelRp GetAllotmentHotel(GetAllotmentHotelRt GetAllotmentHotelRt) {
            GetAllotmentHotelRp _rtn = new GetAllotmentHotelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAllotmentHotel(GetAllotmentHotelRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region RoomAllotmentQuantityDtl
        public async Task<GetAllotmentHotelDtlRp> GetAllotmentHotelDtlAsync(GetAllotmentHotelDtlRt GetAllotmentHotelDtlRt) {
            GetAllotmentHotelDtlRp _rtn = new GetAllotmentHotelDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAllotmentHotelDtlAsync(GetAllotmentHotelDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAllotmentHotelDtlRp GetAllotmentHotelDtl(GetAllotmentHotelDtlRt GetAllotmentHotelDtlRt) {
            GetAllotmentHotelDtlRp _rtn = new GetAllotmentHotelDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAllotmentHotelDtl(GetAllotmentHotelDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Event Code

        public async Task<GetEventCodeRp> GetEventCodeAsync(GetEventCodeRt GetEventCodeRt) {
            GetEventCodeRp _rtn = new GetEventCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEventCodeAsync(GetEventCodeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetEventCodeRp GetEventCode(GetEventCodeRt GetEventCodeRt) {
            GetEventCodeRp _rtn = new GetEventCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetEventCode(GetEventCodeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetEventCodeRp SetEventCode(SetEventCodeRt pRt, ActionType pType) {
            SetEventCodeRp _rtn = new SetEventCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetEventCode(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region WorkLog
        public async Task<GetWorkLogRp> GetWorkLogAsync(GetWorkLogRt getWorkLogRt) {
            GetWorkLogRp result = new GetWorkLogRp();
            using (var client = CreateClient()) {
                try {
                    result = await client.GetWorkLogAsync(getWorkLogRt);
                } catch (Exception e) {
                    throw e;
                }
            }
            return result;
        }

        public GetRptTaskSheetRp GetRptTaskSheet(GetRptTaskSheetRt pRt) {
            using (var client = CreateClient()) {
                return client.GetRptTaskSheet(pRt);
            }
        }
        #endregion

        #region Counter Log
        public SetCounterLogRp SetCounterLog(SetCounterLogRt setCounterLogRt, ActionType actionType) {
            SetCounterLogRp result = new SetCounterLogRp();
            using (var client = CreateClient()) {
                try {
                    result = client.SetCounterLog(setCounterLogRt, actionType);
                } catch (Exception e) {
                    throw e;
                }
            }

            return result;
        }
        public async Task<SetCounterLogRp> SetCounterLogAsync(SetCounterLogRt setCounterLogRt, ActionType actionType) {
            SetCounterLogRp result = new SetCounterLogRp();
            using (var client = CreateClient()) {
                try {
                    result = await client.SetCounterLogAsync(setCounterLogRt, actionType);
                } catch (Exception e) {
                    throw e;
                }
            }

            return result;
        }
        #endregion

        #region Get Agent/Auth List
        public GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt) {
            GetAgentAuthList_ByAgentCodeInForPassengerRp _rtn = new GetAgentAuthList_ByAgentCodeInForPassengerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentAuthList_ByAgentCodeInForPassenger(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //public GetDeptFollowUserRp GetDeptFollowUsers(GetDeptFollowUserRt pRt) {
        //    GetDeptFollowUserRp _rtn = new GetDeptFollowUserRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = _client.GetDeptFollowUsers(pRt);
        //        } catch {
        //            throw;
        //        }
        //    }
        //    return _rtn;
        //}


        public async Task<GetAgentAuthList_ByAgentCodeInForPassengerRp> GetAgentAuthList_ByAgentCodeInForPassengerAsync(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt) {
            GetAgentAuthList_ByAgentCodeInForPassengerRp _rtn = new GetAgentAuthList_ByAgentCodeInForPassengerRp();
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

        #region PersonTravelDoc
        public async Task<GetPersonTravelDocRp> GetPersonTravelDocAsync(GetPersonTravelDocRt GetPersonTravelDocRt) {
            GetPersonTravelDocRp _rtn = new GetPersonTravelDocRp();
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
        #region Document
        public SetDocumentRp SetDocument(SetDocumentRt pSetDocumentRt) {
            SetDocumentRp _rtn = new SetDocumentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.CRMSetDocument(pSetDocumentRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<SetDocumentRp> SetDocumentAsync(SetDocumentRt pSetDocumentRt) {
            SetDocumentRp _rtn = new SetDocumentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CRMSetDocumentAsync(pSetDocumentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pGetDocumentByRowIDRt) {
            GetDocumentByRowIDRp _rtn = new GetDocumentByRowIDRp();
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

        #region Restaurant Setting

        public GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt GetRestaurantSettingByNameRt) {
            GetRestaurantSettingByNameRp _rtn = new GetRestaurantSettingByNameRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRestaurantSettingByName(GetRestaurantSettingByNameRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRestaurantSettingsRp GetRestaurantSetting(GetRestaurantSettingsRt pGetRestaurantSettingsRt) {
            GetRestaurantSettingsRp _rtn = new GetRestaurantSettingsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRestaurantSettings(pGetRestaurantSettingsRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRestaurantSettingsRp> GetRestaurantSettingAsync(GetRestaurantSettingsRt pGetRestaurantSettingsRt) {
            GetRestaurantSettingsRp _rtn = new GetRestaurantSettingsRp();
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

        #region Voucher
        public async Task<GetVoucherRp> GetVoucherAsync(GetVoucherRt GetVoucherRt) {
            GetVoucherRp _rtn = new GetVoucherRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVoucherAsync(GetVoucherRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetVoucherRp SetVoucher(SetVoucherRt pRt, ActionType pType) {
            SetVoucherRp _rtn = new SetVoucherRp();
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
        public async Task<GetCmpLineGrpRp> GetCmpLineGrpAsync() {
            GetCmpLineGrpRp _rtn = new GetCmpLineGrpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCmpyLineGrpAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCmpLineGrpRp GetCmpLineGrp() {
            GetCmpLineGrpRp _rtn = new GetCmpLineGrpRp();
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

        #region Booking
        public GetComplaintRp GetComplaint(GetComplaintRt pRt) {
            var response = new GetComplaintRp();
            using (var client = CreateClient()) {
                response = client.GetComplaint(pRt);
            }

            return response;
        }

        public async Task<GetComplaintRp> GetComplaintAsync(GetComplaintRt pRt) {
            var response = new GetComplaintRp();
            using (var client = CreateClient()) {
                response = await client.GetComplaintAsync(pRt);
            }

            return response;
        }

        public GetBookingRp GetBooking(GetBookingRt pRt) {
            var response = new GetBookingRp();
            using (var client = CreateClient()) {
                response = client.GetBooking(pRt);
            }

            return response;
        }

        public async Task<GetBookingRp> GetBookingAsync(GetBookingRt pRt) {
            var response = new GetBookingRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingAsync(pRt);
            }

            return response;
        }

        public GetRoomBookingRefNoByRidRp GetRoomBookingRefNoByRid(GetRoomBookingRefNoByRidRt pRt) {
            var response = new GetRoomBookingRefNoByRidRp();
            using (var client = CreateClient()) {
                response = client.GetRoomBookingRefNoByRid(pRt);
            }

            return response;
        }

        public async Task<GetRoomBookingRefNoByRidRp> GetRoomBookingRefNoByRidAsync(GetRoomBookingRefNoByRidRt pRt) {
            var response = new GetRoomBookingRefNoByRidRp();
            using (var client = CreateClient()) {
                response = await client.GetRoomBookingRefNoByRidAsync(pRt);
            }

            return response;
        }

        public GetAdditionalExpensesByRowIdRp GetAdditionalExpensesByRowId(GetAdditionalExpensesByRowIdRt pRt) {
            var response = new GetAdditionalExpensesByRowIdRp();
            using (var client = CreateClient()) {
                response = client.GetAdditionalExpensesByRowId(pRt);
            }

            return response;
        }

        public async Task<GetAdditionalExpensesByRowIdRp> GetAdditionalExpensesByRowIdAsync(GetAdditionalExpensesByRowIdRt pRt) {
            var response = new GetAdditionalExpensesByRowIdRp();
            using (var client = CreateClient()) {
                response = await client.GetAdditionalExpensesByRowIdAsync(pRt);
            }

            return response;
        }

        public GetAdditionalExpenseRp GetAdditionalExpense(GetAdditionalExpenseRt pRt) {
            var response = new GetAdditionalExpenseRp();
            using (var client = CreateClient()) {
                response = client.GetAdditionalExpense(pRt);
            }

            return response;
        }

        public async Task<GetAdditionalExpenseRp> GetAdditionalExpenseAsync(GetAdditionalExpenseRt pRt) {
            var response = new GetAdditionalExpenseRp();
            using (var client = CreateClient()) {
                response = await client.GetAdditionalExpenseAsync(pRt);
            }

            return response;
        }

        public GetCheckInServiceRp GetCheckInService(GetCheckInServiceRt pRt) {
            var response = new GetCheckInServiceRp();
            using (var client = CreateClient()) {
                response = client.GetCheckInService(pRt);
            }

            return response;
        }

        public async Task<GetCheckInServiceRp> GetCheckInServiceAsync(GetCheckInServiceRt pRt) {
            var response = new GetCheckInServiceRp();
            using (var client = CreateClient()) {
                response = await client.GetCheckInServiceAsync(pRt);
            }

            return response;
        }

        public GetBookingFerryRp GetBookingFerry(GetBookingFerryRt pRt) {
            var response = new GetBookingFerryRp();
            using (var client = CreateClient()) {
                response = client.GetBookingFerry(pRt);
            }

            return response;
        }

        public async Task<GetBookingFerryRp> GetBookingFerryAsync(GetBookingFerryRt pRt) {
            var response = new GetBookingFerryRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingFerryAsync(pRt);
            }

            return response;
        }

        public GetBookingHeliRp GetBookingHeli(GetBookingHeliRt pRt) {
            var response = new GetBookingHeliRp();
            using (var client = CreateClient()) {
                response = client.GetBookingHeli(pRt);
            }

            return response;
        }

        public async Task<GetBookingHeliRp> GetBookingHeliAsync(GetBookingHeliRt pRt) {
            var response = new GetBookingHeliRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingHeliAsync(pRt);
            }

            return response;
        }

        public GetBookingHotelByBookingRidRp GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt) {
            var response = new GetBookingHotelByBookingRidRp();
            using (var client = CreateClient()) {
                response = client.GetBookingHotelByBookingRid(pRt);
            }

            return response;
        }

        public async Task<GetBookingHotelByBookingRidRp> GetBookingHotelByBookingRidAsync(GetBookingHotelByBookingRidRt pRt) {
            var response = new GetBookingHotelByBookingRidRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingHotelByBookingRidAsync(pRt);
            }

            return response;
        }

        public GetBookingLeadingRp GetBookingLeading(GetBookingLeadingRt pRt) {
            var response = new GetBookingLeadingRp();
            using (var client = CreateClient()) {
                response = client.GetBookingLeading(pRt);
            }

            return response;
        }

        public async Task<GetBookingLeadingRp> GetBookingLeadingAsync(GetBookingLeadingRt pRt) {
            var response = new GetBookingLeadingRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingLeadingAsync(pRt);
            }

            return response;
        }

        public GetBookingPickUpRp GetBookingPickUp(GetBookingPickUpRt pRt) {
            var response = new GetBookingPickUpRp();
            using (var client = CreateClient()) {
                response = client.GetBookingPickUp(pRt);
            }

            return response;
        }

        public async Task<GetBookingPickUpRp> GetBookingPickUpAsync(GetBookingPickUpRt pRt) {
            var response = new GetBookingPickUpRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingPickUpAsync(pRt);
            }

            return response;
        }

        public GetBookingPrivatePlaneRp GetBookingPrivatePlane(GetBookingPrivatePlaneRt pRt) {
            var response = new GetBookingPrivatePlaneRp();
            using (var client = CreateClient()) {
                response = client.GetBookingPrivatePlane(pRt);
            }

            return response;
        }

        public async Task<GetBookingPrivatePlaneRp> GetBookingPrivatePlaneAsync(GetBookingPrivatePlaneRt pRt) {
            var response = new GetBookingPrivatePlaneRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingPrivatePlaneAsync(pRt);
            }

            return response;
        }

        public GetBookingRestaurantRp GetBookingRestaurant(GetBookingRestaurantRt pRt) {
            var response = new GetBookingRestaurantRp();
            using (var client = CreateClient()) {
                response = client.GetBookingRestaurant(pRt);
            }

            return response;
        }

        public async Task<GetBookingRestaurantRp> GetBookingRestaurantAsync(GetBookingRestaurantRt pRt) {
            var response = new GetBookingRestaurantRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingRestaurantAsync(pRt);
            }

            return response;
        }

        public GetBookingShowTicketRp GetBookingShowTicket(GetShowTicketBookingLstRt pRt) {
            var response = new GetBookingShowTicketRp();
            using (var client = CreateClient()) {
                response = client.GetBookingShowTicket(pRt);
            }

            return response;
        }

        public async Task<GetBookingShowTicketRp> GetBookingShowTicketAsync(GetShowTicketBookingLstRt pRt) {
            var response = new GetBookingShowTicketRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingShowTicketAsync(pRt);
            }

            return response;
        }

        public GetBookingTourGuideRp GetBookingTourGuide(GetBookingTourGuideRt pRt) {
            var response = new GetBookingTourGuideRp();
            using (var client = CreateClient()) {
                response = client.GetBookingTourGuide(pRt);
            }

            return response;
        }

        public async Task<GetBookingTourGuideRp> GetBookingTourGuideAsync(GetBookingTourGuideRt pRt) {
            var response = new GetBookingTourGuideRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingTourGuideAsync(pRt);
            }

            return response;
        }

        public GetBookingTravelPackageRp GetBookingTravelPackage(GetBookingTravelPackageRt pRt) {
            var response = new GetBookingTravelPackageRp();
            using (var client = CreateClient()) {
                response = client.GetBookingTravelPackage(pRt);
            }

            return response;
        }

        public async Task<GetBookingTravelPackageRp> GetBookingTravelPackageAsync(GetBookingTravelPackageRt pRt) {
            var response = new GetBookingTravelPackageRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingTravelPackageAsync(pRt);
            }

            return response;
        }

        public GetBookingVisaRp GetBookingVisa(GetBookingVisaRt pRt) {
            var response = new GetBookingVisaRp();
            using (var client = CreateClient()) {
                response = client.GetBookingVisa(pRt);
            }

            return response;
        }

        public async Task<GetBookingVisaRp> GetBookingVisaAsync(GetBookingVisaRt pRt) {
            var response = new GetBookingVisaRp();
            using (var client = CreateClient()) {
                response = await client.GetBookingVisaAsync(pRt);
            }

            return response;
        }
        #endregion

        #region edit serverCounter status for ecounterLog
        public SetServerCounterLogRp SetServerCounterLog(SetServiceCounterLogRt pRt, ActionType type) {
            var response = new SetServerCounterLogRp();
            using (var client = CreateClient()) {
                response = client.SetServerCounterLog(pRt, type);
            }

            return response;
        }
        #endregion

        #region Hotel Booking Request
        public GetHotelBookingRequestRp GetHotelBookingRequest(GetHotelBookingRequestRt pRt) {
            using (var client = CreateClient()) {
                return client.GetHotelBookingRequest(pRt);
            }
        }

        public GetHotelRequestDtlByRidRp GetHotelRequestDtlByRid(GetHotelRequestDtlByRidRt pRt) {
            using (var client = CreateClient()) {
                return client.GetHotelRequestDtlByRid(pRt);
            }
        }
        #endregion

        #region TravelPackageType

        public async Task<GetTravelPackageTypeRp> GetTravelPackageTypeAsync(GetTravelPackageTypeRt GetRt) {
            GetTravelPackageTypeRp _rtn = new GetTravelPackageTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTravelPackageTypeAsync(GetRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTravelPackageTypeRp GetTravelPackageType(GetTravelPackageTypeRt GetRt) {
            GetTravelPackageTypeRp _rtn = new GetTravelPackageTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTravelPackageType(GetRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetTravelPackageTypeRp SetTravelPackageType(SetTravelPackageTypeRt pRt, ActionType pType) {
            SetTravelPackageTypeRp _rtn = new SetTravelPackageTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTravelPackageType(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion
        #region Event
        public async Task<GetEventLstRp> GetEventLstAsync(GetEventLstRt GetRt) {
            GetEventLstRp _rtn = new GetEventLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEventLstAsync(GetRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetEventLstRp GetEventLst(GetEventLstRt GetRt) {
            GetEventLstRp _rtn = new GetEventLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetEventLst(GetRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetEventRp> GetEventAsync(GetEventRt GetRt) {
            GetEventRp _rtn = new GetEventRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEventAsync(GetRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetEventRp GetEvent(GetEventRt GetRt) {
            GetEventRp _rtn = new GetEventRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetEvent(GetRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetEventRp SetEvent(SetEventRt pRt, ActionType pType) {
            SetEventRp _rtn = new SetEventRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetEvent(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion
    }
}
