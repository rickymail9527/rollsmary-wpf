using CRM.Data.Infos.Master;
using CRM.Data.Infos.Report;
using CRM.Data.RequestModels.Master;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Master;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class MasterService : IMasterService {
        private TResult Invoke<TResult>(Func<MasterInfo, TResult> pMethod, ref string pMsg) {
            var _result = default(TResult);

            try {
                var _info = new MasterInfo();

                _result = pMethod.Invoke(_info);

                pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
            } catch (Exception e) {
                _result = default(TResult);

                pMsg = $"{e.Message}{pMsg}";
            }

            return _result;
        }

        private TResult Report_Invoke<TResult>(Func<ReportInfo, TResult> pMethod, ref string pMsg) {
            var _result = default(TResult);

            try {
                var _info = new ReportInfo();

                _result = pMethod.Invoke(_info);

                pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
            } catch (Exception e) {
                _result = default(TResult);

                pMsg = $"{e.Message}{pMsg}";
            }

            return _result;
        }

        #region Document
        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
            var _rp = new SetDocumentRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetDocument(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt) {
            var _rp = new GetDocumentByRowIDRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetDocumentByRowID(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region mLookUp
        public SetLookUpRp SetLookUp(SetLookUpRt pRt, ActionType pType) {
            var _rp = new SetLookUpRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetLookUp(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetLookUpRp GetLookUp(GetLookUpRt pRt) {
            var _rp = new GetLookUpRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetLookUp(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetLookUpTypeRp GetLookUpType() {
            var _rp = new GetLookUpTypeRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetLookUpType(ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Hotel、Room、Allotment、Quantity、Price
        public SetHotelRp SetHotel(SetHotelRt pRt, ActionType pType) {
            var _rp = new SetHotelRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetHotel(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelLstRp GetHotelLst(GetHotelLstRt pRt) {
            var _rp = new GetHotelLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetHotelRoomRp SetHotelRoom(SetHotelRoomRt pRt, ActionType pType) {
            var _rp = new SetHotelRoomRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetHotelRoom(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelRoomLstRp GetHotelRoomLst(GetHotelRoomLstRt pRt) {
            var _rp = new GetHotelRoomLstRp();
            string _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelRoomLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetHotelRoomPricingRp SetHotelRoomPricing(SetHotelRoomPricingRt pRt, ActionType pType) {
            var _rp = new SetHotelRoomPricingRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetHotelRoomPricing(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelRoomPricingLstRp GetHotelRoomPricingLst(GetHotelRoomPricingLstRt pRt) {
            var _rp = new GetHotelRoomPricingLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelRoomPricingLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public ActionRoomAllotmentRp ActionRoomAllotment(ActionRoomAllotmentRt pRt, ActionType pType) {
            var _rp = new ActionRoomAllotmentRp();
            int? _errCode = 0;
            var _msg = string.Empty;
            long? pRoomAllotmentRID = 0;

            _rp.wLst = this.Invoke(_info => _info.ActionRoomAllotment(pRt, pType, ref pRoomAllotmentRID, ref _errCode, ref _msg), ref _msg);
            _rp.wRoomAllotmentRID = pRoomAllotmentRID;
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetRoomAllotmentLstRp GetRoomAllotmentLst(GetRoomAllotmentLstRt pRt) {
            var _rp = new GetRoomAllotmentLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRoomAllotmentLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public ActionAllotmentHotelRp ActionAllotmentHotel(ActionAllotmentHotelRt pRt, ActionType pType) {
            var _rp = new ActionAllotmentHotelRp();
            int? _errCode = 0;
            var _msg = string.Empty;
            long? pAllotmentHotelRID = pRt.pAllotmentHotelResult?.RowID;

            _rp.wLst = this.Invoke(_info => _info.ActionAllotmentHotel(pRt, pType, ref pAllotmentHotelRID, ref _errCode, ref _msg), ref _msg);
            _rp.wAllotmentHotelRid = pAllotmentHotelRID.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetAllotmentHotelLstRp GetAllotmentHotelLst(GetAllotmentHotelLstRt pRt) {
            var _rp = new GetAllotmentHotelLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAllotmentHotelLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAllotmentHotelDtlRp GetAllotmentHotelDtl(GetAllotmentHotelDtlRt pRt) {
            var _rp = new GetAllotmentHotelDtlRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAllotmentHotelDtl(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetRoomAllotmentServiceCounterRp GetRoomAllotmentServiceCounter(GetRoomAllotmentServiceCounterRt pRt) {
            var _rp = new GetRoomAllotmentServiceCounterRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRoomAllotmentServiceCounter(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Service Counter
        public SetServiceCounterRp SetServiceCounter(SetServiceCounterRt pRt, ActionType pType) {
            var _rp = new SetServiceCounterRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetServiceCounter(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetServiceCounterLstRp GetServiceCounterLst(GetServiceCounterLstRt pRt) {
            var _rp = new GetServiceCounterLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetServiceCounterLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetServiceCounterContactRp SetServiceCounterContact(SetServiceCounterContactRt pRt, ActionType pType) {
            var _rp = new SetServiceCounterContactRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetServiceCounterContact(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetServiceCounterContactRp GetServiceCounterContact(GetServiceCounterContactRt pRt) {
            var _rp = new GetServiceCounterContactRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetServiceCounterContact(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetServiceCounterLogRp SetServiceCounterLog(SetServiceCounterLogRt pRt, ActionType pType) {
            var _rp = new SetServiceCounterLogRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetServiceCounterLog(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetServiceCounterLogLstRp GetServiceCounterLogLst(GetServiceCounterLogLstRt pRt) {
            var _rp = new GetServiceCounterLogLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetServiceCounterLogLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCounterLogLstRp GetCounterLogLst(GetCounterLogLstRt pRt) {
            var _rp = new GetCounterLogLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCounterLogLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetCounterLogRp SetCounterLog(SetCounterLogRt pRt, ActionType pType) {
            var _rp = new SetCounterLogRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetCounterLog(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Route
        public SetRouteRp SetRoute(SetRouteRt pRt, ActionType pType) {
            var _rp = new SetRouteRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetRoute(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetRouteLstRp GetRouteLst(GetRouteLstRt pRt) {
            var _rp = new GetRouteLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRouteLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Expense Type
        public SetExpenseTypeRp SetExpenseType(SetExpenseTypeRt pRt, ActionType pType) {
            var _rp = new SetExpenseTypeRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetExpenseType(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetExpenseTypeLstRp GetExpenseTypeLst(GetExpenseTypeLstRt pRt) {
            var _rp = new GetExpenseTypeLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetExpenseTypeLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetExpenseSubtypeRp SetExpenseSubtype(SetExpenseSubtypeRt pRt, ActionType pType) {
            var _rp = new SetExpenseSubtypeRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetExpenseSubtype(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetExpenseSubtypeLstRp GetExpenseSubtypeLst(GetExpenseSubtypeLstRt pRt) {
            var _rp = new GetExpenseSubtypeLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetExpenseSubtypeLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region TravelAgency
        public SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt pRt, ActionType pType) {
            var _rp = new SetTravelAgencyRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetTravelAgency(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetTravelAgencyLstRp GetTravelAgencyLst(GetTravelAgencyLstRt pRt) {
            var _rp = new GetTravelAgencyLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTravelAgencyLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region TicketCollectionPoint
        public SetTicketCollectionPointRp SetTicketCollectionPoint(SetTicketCollectionPointRt pRt, ActionType pType) {
            var _rp = new SetTicketCollectionPointRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetTicketCollectionPoint(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetTicketCollectionPointLstRp GetTicketCollectionPointLst(GetTicketCollectionPointLstRt pRt) {
            var _rp = new GetTicketCollectionPointLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTicketCollectionPointLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Person
        public SetPersonRp SetPerson(SetPersonRt pRt, ActionType pType) {
            var _rp = new SetPersonRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetPerson(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetPersonLstRp GetPersonLst(GetPersonLstRt pRt) {
            var _rp = new GetPersonLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPersonLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPersonRp GetPerson(GetPersonRt pRt) {
            var _rp = new GetPersonRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPerson(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPersonByAgentCodeInRp GetPersonByAgentCodeIn(GetPersonByAgentCodeInRt pRt) {
            var _rp = new GetPersonByAgentCodeInRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPersonByAgentCodeIn(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType pType) {
            var _rp = new SetPersonTravelDocRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetPersonTravelDoc(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetPersonTravelDocLstRp GetPersonTravelDocLst(GetPersonTravelDocLstRt pRt) {
            var _rp = new GetPersonTravelDocLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPersonTravelDocLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPersonRelationshipRp GetPersonRelationship(GetPersonRelationshipRt pRt) {
            var _rp = new GetPersonRelationshipRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPersonRelationship(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPersonPreferenceRp GetPersonPreference(GetPersonPreferenceRt pRt) {
            var _rp = new GetPersonPreferenceRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPersonPreference(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPersonMemberCardRp GetPersonMemberCard(GetPersonMemberCardRt pRt) {
            var _rp = new GetPersonMemberCardRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPersonMemberCard(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Airport
        public SetAirportRp SetAirport(SetAirportRt pRt, ActionType pType) {
            var _rp = new SetAirportRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetAirport(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetAirportLstRp GetAirportLst(GetAirportLstRt pRt) {
            var _rp = new GetAirportLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAirportLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAirportRp GetAirport(GetAirportRt pRt) {
            var _rp = new GetAirportRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAirport(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region ActionClientSettings
        public ActionClientSettingRp ActionClientSetting(ActionClientSettingRt pRt, ActionType pType) {
            var _rp = new ActionClientSettingRp();
            int? _errCode = 0;
            var _msg = string.Empty;
            long? pPersonRID = pRt.pClientInfoResult?.RowID;

            _rp.wLst = this.Invoke(_info => _info.ActionClientSettings(pRt, pType, pPersonRID, ref pPersonRID, ref _errCode, ref _msg), ref _msg);
            _rp.wPersonRowID = pPersonRID.GetValueOrDefault();
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region TaskSheetType
        public SetTaskSheetTypeRp SetTaskSheetType(SetTaskSheetTypeRt pRt, ActionType pType) {
            var _rp = new SetTaskSheetTypeRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetTaskSheetType(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetTaskSheetTypeLstRp GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt) {
            var _rp = new GetTaskSheetTypeLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTaskSheetTypeLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetTaskSheetTypeRp GetTaskSheetType(GetTaskSheetTypeRt pRt) {
            var _rp = new GetTaskSheetTypeRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTaskSheetType(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetTaskSheetTypeForOptionRp GetTaskSheetTypeForOption(GetTaskSheetTypeForOptionRt pRt) {
            var _rp = new GetTaskSheetTypeForOptionRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTaskSheetTypeForOption(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Spa
        public SetSpaRp SetSpa(SetSpaRt pRt, ActionType pType) {
            var _rp = new SetSpaRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetSpa(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetSpaLstRp GetSpaLst(GetSpaLstRt pRt) {
            var _rp = new GetSpaLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetSpaLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Shift
        public SetShiftRp SetShift(SetShiftRt pRt, ActionType pType) {
            var _rp = new SetShiftRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetShift(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetShiftLstRp GetShiftLst(GetShiftLstRt pRt) {
            var _rp = new GetShiftLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetShiftLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetShiftByDepartmentRp GetShiftByDepartment(GetShiftByDepartmentRt pRt) {
            var _rp = new GetShiftByDepartmentRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetShiftByDepartment(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetShiftHandoverRp SetShiftHandover(SetShiftHandoverRt pRt, ActionType pType) {
            var _rp = new SetShiftHandoverRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetShiftHandover(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetShiftHandoverLstRp GetShiftHandoverLst(GetShiftHandoverLstRt pRt) {
            var _rp = new GetShiftHandoverLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetShiftHandoverLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Show Ticket
        public SetShowRp SetShow(SetShowRt pRt, ActionType pType) {
            var _rp = new SetShowRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetShow(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetShowLstRp GetShowLst(GetShowLstRt pRt) {
            var _rp = new GetShowLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetShowLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetShowTicketPriceRp SetShowTicketPrice(SetShowTicketPriceRt pRt, ActionType pType) {
            var _rp = new SetShowTicketPriceRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetShowTicketPrice(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetShowTicketPriceByShowIDRp GetShowTicketPriceByShowID(GetShowTicketPriceByShowIDRt pRt) {
            var _rp = new GetShowTicketPriceByShowIDRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetShowTicketPriceByShowID(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Restaurant
        public SetRestaurantRp SetRestaurant(SetRestaurantRt pRt, ActionType pType) {
            var _rp = new SetRestaurantRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.rLst = this.Invoke(_info => _info.SetRestaurant(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetRestaurantLstRp GetRestaurantLst(GetRestaurantLstRt pRt) {
            var _rp = new GetRestaurantLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRestaurantLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Event Code
        public SetEventCodeRp SetEventCode(SetEventCodeRt pRt, ActionType pType) {
            var _rp = new SetEventCodeRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetEventCode(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetEventCodeLstRp GetEventCodeLst(GetEventCodeLstRt pRt) {
            var _rp = new GetEventCodeLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetEventCodeLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Work Log
        public GetWorkLogLstRp GetWorkLogLst(GetWorkLogLstRt pRt) {
            var _rp = new GetWorkLogLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTaskSheetLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetRptTaskSheetRp GetRptTaskSheet(GetRptTaskSheetRt pRt) {
            var _rp = new GetRptTaskSheetRp();
            var _msg = string.Empty;

            var _filterLst = new Dictionary<string, string> {
                    { "pAgentCodeIn", pRt.pAgentCodeIn },
                    { "pDeptCd", pRt.pDeptCd },
                    { "pCounterRid", pRt.pCounterRid},
                    { "pFromDate", pRt.pFromDate?.ToString("yyyy-MM-dd HH:mm:ss")},
                    { "pToDate", pRt.pToDate?.ToString("yyyy-MM-dd HH:mm:ss")},
                    { "pTaskSheetStatus", pRt.pTaskSheetStatus}
                };

            var pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(x => $"{x.Key}=\"{x.Value}\""))}/>";

            _rp.wData = this.Report_Invoke(_info => _info.GetTaskSheetReport(pXMLFilter, pRt.pLangCd, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Voucher
        public SetVoucherRp SetVoucher(SetVoucherRt pRt, ActionType pType) {
            var _rp = new SetVoucherRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetVoucher(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetVoucherLstRp GetVoucherLst(GetVoucherLstRt pRt) {
            var _rp = new GetVoucherLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetVoucherLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;

        }

        public GetCompanyLineGrpLstRp GetCompanyLineGrpLst() {
            var _rp = new GetCompanyLineGrpLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCompanyLineGrpLst(ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region TravelPackageType
        public SetTravelPackageTypeRp SetTravelPackageType(SetTravelPackageTypeRt pRt, ActionType pType) {
            var _rp = new SetTravelPackageTypeRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetTravelPackageType(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt) {
            var _rp = new GetTravelPackageTypeLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTravelPackageTypeLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Event
        public SetEventRp SetEvent(SetEventRt pRt, ActionType pType) {
            var _rp = new SetEventRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetEvent(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetEventLstRp GetEventLst(GetEventLstRt pRt) {
            var _rp = new GetEventLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetEventLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        public GetEventRp GetEvent(GetEventRt pRt) {
            var _rp = new GetEventRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetEvent(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion
    }
}
