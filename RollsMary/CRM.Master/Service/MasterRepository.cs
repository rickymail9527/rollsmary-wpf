using CRM.Master.MasterService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace CRM.Master.Service {
    public class MasterRepository : IMasterRepository {
        #region Service Client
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
        #endregion

        private TResult Invoke<TResult>(Func<MasterServiceClient, TResult> pMethod) {
            try {
                using (var _client = CreateClient()) {
                    return pMethod.Invoke(_client);
                }
            } catch (Exception e) {
                // 把異常拋出到上一層，不能直接吃掉
                throw e;
            }
        }

        #region Document
        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
            return this.Invoke(_client => _client.SetDocument(pRt));
        }

        public GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt) {
            return this.Invoke(_client => _client.GetDocumentByRowID(pRt));
        }
        #endregion

        #region mLookUp
        public SetLookUpRp SetLookUp(SetLookUpRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetLookUp(pRt, pType));
        }

        public GetLookUpRp GetLookUp(GetLookUpRt pRt) {
            return this.Invoke(_client => _client.GetLookUp(pRt));
        }

        public GetLookUpTypeRp GetLookUpType() {
            return this.Invoke(_client => _client.GetLookUpType());
        }
        #endregion

        #region Hotel、Room、Allotment、Quantity、Price
        public SetHotelRp SetHotel(SetHotelRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetHotel(pRt, pType));
        }

        public GetHotelLstRp GetHotelLst(GetHotelLstRt pRt) {
            return this.Invoke(_client => _client.GetHotelLst(pRt));
        }

        public SetHotelRoomRp SetHotelRoom(SetHotelRoomRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetHotelRoom(pRt, pType));
        }

        public GetHotelRoomLstRp GetHotelRoomLst(GetHotelRoomLstRt pRt) {
            return this.Invoke(_client => _client.GetHotelRoomLst(pRt));
        }

        public SetHotelRoomPricingRp SetHotelRoomPricing(SetHotelRoomPricingRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetHotelRoomPricing(pRt, pType));
        }

        public GetHotelRoomPricingLstRp GetHotelRoomPricingLst(GetHotelRoomPricingLstRt pRt) {
            return this.Invoke(_client => _client.GetHotelRoomPricingLst(pRt));
        }

        public ActionRoomAllotmentRp ActionRoomAllotment(ActionRoomAllotmentRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionRoomAllotment(pRt, pType));
        }

        public GetRoomAllotmentLstRp GetRoomAllotmentLst(GetRoomAllotmentLstRt pRt) {
            return this.Invoke(_client => _client.GetRoomAllotmentLst(pRt));
        }

        public ActionAllotmentHotelRp ActionAllotmentHotel(ActionAllotmentHotelRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionAllotmentHotel(pRt, pType));
        }

        public GetAllotmentHotelLstRp GetAllotmentHotelLst(GetAllotmentHotelLstRt pRt) {
            return this.Invoke(_client => _client.GetAllotmentHotelLst(pRt));
        }

        public GetAllotmentHotelDtlRp GetAllotmentHotelDtl(GetAllotmentHotelDtlRt pRt) {
            return this.Invoke(_client => _client.GetAllotmentHotelDtl(pRt));
        }

        public GetRoomAllotmentServiceCounterRp GetRoomAllotmentServiceCounter(GetRoomAllotmentServiceCounterRt pRt) {
            return this.Invoke(_client => _client.GetRoomAllotmentServiceCounter(pRt));
        }
        #endregion

        #region Service Counter
        public SetServiceCounterRp SetServiceCounter(SetServiceCounterRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetServiceCounter(pRt, pType));
        }

        public GetServiceCounterLstRp GetServiceCounterLst(GetServiceCounterLstRt pRt) {
            return this.Invoke(_client => _client.GetServiceCounterLst(pRt));
        }

        public SetServiceCounterContactRp SetServiceCounterContact(SetServiceCounterContactRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetServiceCounterContact(pRt, pType));
        }

        public GetServiceCounterContactRp GetServiceCounterContact(GetServiceCounterContactRt pRt) {
            return this.Invoke(_client => _client.GetServiceCounterContact(pRt));
        }

        public SetServiceCounterLogRp SetServiceCounterLog(SetServiceCounterLogRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetServiceCounterLog(pRt, pType));
        }

        public GetServiceCounterLogLstRp GetServiceCounterLogLst(GetServiceCounterLogLstRt pRt) {
            return this.Invoke(_client => _client.GetServiceCounterLogLst(pRt));
        }

        public GetCounterLogLstRp GetCounterLogLst(GetCounterLogLstRt pRt) {
            return this.Invoke(_client => _client.GetCounterLogLst(pRt));
        }

        public SetCounterLogRp SetCounterLog(SetCounterLogRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetCounterLog(pRt, pType));
        }
        #endregion

        #region Route     
        public SetRouteRp SetRoute(SetRouteRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetRoute(pRt, pType));
        }

        public GetRouteLstRp GetRouteLst(GetRouteLstRt pRt) {
            return this.Invoke(_client => _client.GetRouteLst(pRt));
        }
        #endregion

        #region ExpenseType           
        public SetExpenseTypeRp SetExpenseType(SetExpenseTypeRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetExpenseType(pRt, pType));
        }

        public GetExpenseTypeLstRp GetExpenseTypeLst(GetExpenseTypeLstRt pRt) {
            return this.Invoke(_client => _client.GetExpenseTypeLst(pRt));
        }

        public SetExpenseSubtypeRp SetExpenseSubtype(SetExpenseSubtypeRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetExpenseSubtype(pRt, pType));
        }

        public GetExpenseSubtypeLstRp GetExpenseSubtypeLst(GetExpenseSubtypeLstRt pRt) {
            return this.Invoke(_client => _client.GetExpenseSubtypeLst(pRt));
        }
        #endregion

        #region TravelAgency
        public SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetTravelAgency(pRt, pType));
        }

        public GetTravelAgencyLstRp GetTravelAgencyLst(GetTravelAgencyLstRt pRt) {
            return this.Invoke(_client => _client.GetTravelAgencyLst(pRt));
        }
        #endregion

        #region TicketCollectionPoint
        public SetTicketCollectionPointRp SetTicketCollectionPoint(SetTicketCollectionPointRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetTicketCollectionPoint(pRt, pType));
        }

        public GetTicketCollectionPointLstRp GetTicketCollectionPointLst(GetTicketCollectionPointLstRt pRt) {
            return this.Invoke(_client => _client.GetTicketCollectionPointLst(pRt));
        }
        #endregion

        #region Person
        public SetPersonRp SetPerson(SetPersonRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetPerson(pRt, pType));
        }

        public GetPersonLstRp GetPersonLst(GetPersonLstRt pRt) {
            return this.Invoke(_client => _client.GetPersonLst(pRt));
        }

        public GetPersonRp GetPerson(GetPersonRt pRt) {
            return this.Invoke(_client => _client.GetPerson(pRt));
        }

        public GetPersonByAgentCodeInRp GetPersonByAgentCodeIn(GetPersonByAgentCodeInRt pRt) {
            return this.Invoke(_client => _client.GetPersonByAgentCodeIn(pRt));
        }

        public GetPersonRelationshipRp GetPersonRelationship(GetPersonRelationshipRt pRt) {
            return this.Invoke(_client => _client.GetPersonRelationship(pRt));
        }

        public GetPersonPreferenceRp GetPersonPreference(GetPersonPreferenceRt pRt) {
            return this.Invoke(_client => _client.GetPersonPreference(pRt));
        }

        public GetPersonMemberCardRp GetPersonMemberCard(GetPersonMemberCardRt pRt) {
            return this.Invoke(_client => _client.GetPersonMemberCard(pRt));
        }

        public SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetPersonTravelDoc(pRt, pType));
        }

        public GetPersonTravelDocLstRp GetPersonTravelDocLst(GetPersonTravelDocLstRt pRt) {
            return this.Invoke(_client => _client.GetPersonTravelDocLst(pRt));
        }
        #endregion

        #region Airport
        public SetAirportRp SetAirport(SetAirportRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetAirport(pRt, pType));
        }

        public GetAirportLstRp GetAirportLst(GetAirportLstRt pRt) {
            return this.Invoke(_client => _client.GetAirportLst(pRt));
        }

        public GetAirportRp GetAirport(GetAirportRt pRt) {
            return this.Invoke(_client => _client.GetAirport(pRt));
        }
        #endregion

        #region Client
        public ActionClientSettingRp ActionClientSetting(ActionClientSettingRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionClientSetting(pRt, pType));
        }
        #endregion

        #region TaskSheetType
        public SetTaskSheetTypeRp SetTaskSheetType(SetTaskSheetTypeRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetTaskSheetType(pRt, pType));
        }

        public GetTaskSheetTypeLstRp GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt) {
            return this.Invoke(_client => _client.GetTaskSheetTypeLst(pRt));
        }

        public GetTaskSheetTypeRp GetTaskSheetType(GetTaskSheetTypeRt pRt) {
            return this.Invoke(_client => _client.GetTaskSheetType(pRt));
        }

        public GetTaskSheetTypeForOptionRp GetTaskSheetTypeForOption(GetTaskSheetTypeForOptionRt pRt) {
            return this.Invoke(_client => _client.GetTaskSheetTypeForOption(pRt));
        }
        #endregion

        #region Spa
        public SetSpaRp SetSpa(SetSpaRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetSpa(pRt, pType));
        }

        public GetSpaLstRp GetSpaLst(GetSpaLstRt pRt) {
            return this.Invoke(_client => _client.GetSpaLst(pRt));
        }
        #endregion

        #region Shift
        public SetShiftRp SetShift(SetShiftRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetShift(pRt, pType));
        }

        public GetShiftLstRp GetShiftLst(GetShiftLstRt pRt) {
            return this.Invoke(_client => _client.GetShiftLst(pRt));
        }

        public SetShiftHandoverRp SetShiftHandover(SetShiftHandoverRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetShiftHandover(pRt, pType));
        }

        public GetShiftHandoverLstRp GetShiftHandoverLst(GetShiftHandoverLstRt pRt) {
            return this.Invoke(_client => _client.GetShiftHandoverLst(pRt));
        }

        public GetShiftByDepartmentRp GetShiftByDepartment(GetShiftByDepartmentRt pRt) {
            return this.Invoke(_client => _client.GetShiftByDepartment(pRt));
        }
        #endregion

        #region Show Ticket
        public SetShowRp SetShow(SetShowRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetShow(pRt, pType));
        }

        public GetShowLstRp GetShowLst(GetShowLstRt pRt) {
            return this.Invoke(_client => _client.GetShowLst(pRt));
        }

        public SetShowTicketPriceRp SetShowTicketPrice(SetShowTicketPriceRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetShowTicketPrice(pRt, pType));
        }

        public GetShowTicketPriceByShowIDRp GetShowTicketPriceByShowID(GetShowTicketPriceByShowIDRt pRt) {
            return this.Invoke(_client => _client.GetShowTicketPriceByShowID(pRt));
        }
        #endregion

        #region Restaurant
        public SetRestaurantRp SetRestaurant(SetRestaurantRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetRestaurant(pRt, pType));
        }

        public GetRestaurantLstRp GetRestaurantLst(GetRestaurantLstRt pRt) {
            return this.Invoke(_client => _client.GetRestaurantLst(pRt));
        }
        #endregion

        #region Event Code
        public SetEventCodeRp SetEventCode(SetEventCodeRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetEventCode(pRt, pType));
        }

        public GetEventCodeLstRp GetEventCodeLst(GetEventCodeLstRt pRt) {
            return this.Invoke(_client => _client.GetEventCodeLst(pRt));
        }
        #endregion

        #region WorkLog
        public GetWorkLogLstRp GetWorkLogLst(GetWorkLogLstRt pRt) {
            return this.Invoke(_client => _client.GetWorkLogLst(pRt));
        }

        public GetRptTaskSheetRp GetRptTaskSheet(GetRptTaskSheetRt pRt) {
            return this.Invoke(_client => _client.GetRptTaskSheet(pRt));
        }
        #endregion

        #region Voucher
        public SetVoucherRp SetVoucher(SetVoucherRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetVoucher(pRt, pType));
        }

        public GetVoucherLstRp GetVoucherLst(GetVoucherLstRt pRt) {
            return this.Invoke(_client => _client.GetVoucherLst(pRt));
        }

        public GetCompanyLineGrpLstRp GetCompanyLineGrpLst() {
            return this.Invoke(_client => _client.GetCompanyLineGrpLst());
        }
        #endregion

        #region TravelPackageType
        public SetTravelPackageTypeRp SetTravelPackageType(SetTravelPackageTypeRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetTravelPackageType(pRt, pType));
        }

        public GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt) {
            return this.Invoke(_client => _client.GetTravelPackageTypeLst(pRt));
        }
        #endregion

        #region Event
        public SetEventRp SetEvent(SetEventRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetEvent(pRt, pType));
        }

        public GetEventLstRp GetEventLst(GetEventLstRt pRt) {
            return this.Invoke(_client => _client.GetEventLst(pRt));
        }

        public GetEventRp GetEvent(GetEventRt pRt) {
            return this.Invoke(_client => _client.GetEvent(pRt));
        }
        #endregion
    }
}
