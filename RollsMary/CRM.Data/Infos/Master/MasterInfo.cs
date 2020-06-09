using CRM.Data.DataContext.MasterDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Master;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Xml;
using System.Xml.Linq;

namespace CRM.Data.Infos.Master {
    public class MasterInfo {
        private string crmConnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private string crmdocConnectionString = CRM.Data.Properties.Settings.Default.CRM_DocConnectionString;

        #region Invoker
        private TResult DB_Invoke<TResult>(string pConnectionString, Func<MasterDataContext, TResult> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            var _result = default(TResult);
            try {
                using (var _dc = new MasterDataContext(pConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _result = pMethod.Invoke(_dc);

                    pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception e) {
                pMsg = e.Message;
                _result = default(TResult);
                AcsUtils.WriteEvtLog($"MasterInfo.{pCallerMemberName}", e);
            }

            return _result;
        }

        private List<TResult> CRM_Set<TResult>(Func<MasterDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRM_Get<TResult>(Func<MasterDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRMDoc_Set<TResult>(Func<MasterDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmdocConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRMDoc_Get<TResult>(Func<MasterDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmdocConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }
        #endregion

        #region Document
        public List<SetDocumentResult> SetDocument(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pDocumentLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRMDoc_Set(_dc => _dc.SetDocument(
                pXML,
                pRt.bActionType,
                pRt.bMainCompNo,
                new Binary(pRt.pByteFile),
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetDocumentByRowID_MasterResult> GetDocumentByRowID(GetDocumentByRowIDRt pRt, ref string pMsg) {
            var _lst = this.CRMDoc_Get(_dc => _dc.GetDocumentByRowID_Master(
                pRt.pRowID,
                pRt.pAgentCodeIn,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region mLookUp
        public List<SetLookUpResult> SetLookUp(SetLookUpRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetLookUp(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg.IsNull(pMsg);

            return _result;
        }

        public List<GetLookUpResult> GetLookUp(GetLookUpRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetLookUp(
                pRt.pType,
                pRt.pCode,
                pRt.pTitle,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetLookUpTypeResult> GetLookUpType(ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetLookUpType(), null, ref pMsg);

            return _lst;
        }
        #endregion

        #region Hotel、Room、Allotment、Quantity、Price
        public List<SetHotelResult> SetHotel(SetHotelRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetHotel(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetHotelLstResult> GetHotelLst(GetHotelLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelLst(
                pRt.pName,
                pRt.pEName,
                pRt.pRegion,
                pRt.pDistrictCd,
                pRt.pIsBase,
                pRt.pCode,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetHotelRoomResult> SetHotelRoom(SetHotelRoomRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetHotelRoom(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetHotelRoomLstResult> GetHotelRoomLst(GetHotelRoomLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelRoomLst(
                pRt.pHotelName,
                pRt.pRoomEName,
                pRt.pCode,
                pRt.pName,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetHotelRoomPricingResult> SetHotelRoomPricing(SetHotelRoomPricingRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetHotelRoomPricing(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetHotelRoomPricingLstResult> GetHotelRoomPricingLst(GetHotelRoomPricingLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelRoomPricingLst(
                pRt.pHotelRid,
                pRt.pHotelRoomRid,
                pRt.pIsSpecialDate,
                pRt.pCurrCode,
                pRt.pStartDate,
                pRt.pEndDate,
                pRt.pStatus,
                pRt.pCrtDt,
                pRt.pLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<ActionRoomAllotmentResult> ActionRoomAllotment(ActionRoomAllotmentRt pRt, ActionType pType, ref long? pRoomAllotmentRID, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt, "DataSet", "ActionRoomAllotResult");

            var _errCode = default(int?);
            var _msg = string.Empty;
            var _roomAllotmentRID = default(long?);

            var _result = this.CRM_Set(_dc => _dc.ActionRoomAllotment(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                ref _roomAllotmentRID,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;
            pRoomAllotmentRID = _roomAllotmentRID;

            return _result;
        }

        public List<GetRoomAllotmentLstResult> GetRoomAllotmentLst(GetRoomAllotmentLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRoomAllotmentLst(
                pRt.pName,
                pRt.pCode,
                pRt.pStatus,
                pRt.pLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<ActionAllotmentHotelResult> ActionAllotmentHotel(ActionAllotmentHotelRt pRt, ActionType pType, ref long? pAllotmentHotelRID, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt, "DataSet", "ActionAllotmentHotelResult");

            var _errCode = default(int?);
            var _msg = string.Empty;
            var _allotmentHotelRID = default(long?);

            var _result = this.CRM_Set(_dc => _dc.ActionAllotmentHotel(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                ref _allotmentHotelRID,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;
            pAllotmentHotelRID = _allotmentHotelRID;

            return _result;
        }

        public List<GetAllotmentHotelLstResult> GetAllotmentHotelLst(GetAllotmentHotelLstRt pRt, ref string pMsg) {
            var pCounterRID = pRt.pCounterRidXML?.Count > 0 ? string.Join(",", pRt.pCounterRidXML.Select(item => item.SelectionItem)) : string.Empty;

            var _lst = this.CRM_Get(_dc => _dc.GetAllotmentHotelLst(
                pRt.pHotelRID,
                pRt.pRoomRID,
                pRt.pAllotmentGroupRID,
                pCounterRID,
                pRt.pIsSpecialDate,
                pRt.pStartDate,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAllotmentHotelDtlResult> GetAllotmentHotelDtl(GetAllotmentHotelDtlRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAllotmentHotelDtl(pRt.pAllotmentHotelRID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetRoomAllotmentServiceCounterResult> GetRoomAllotmentServiceCounter(GetRoomAllotmentServiceCounterRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRoomAllotmentServiceCounter(pRt.pAllotmentGroupRID), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region ServiceCounter
        public List<SetServiceCounterResult> SetServiceCounter(SetServiceCounterRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetServiceCounter(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'Y',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetServiceCounterLstResult> GetServiceCounterLst(GetServiceCounterLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetServiceCounterLst(
                pRt.pDefaultHotelCode,
                pRt.pRegion,
                pRt.pName,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetServiceCounterContactResult> SetServiceCounterContact(SetServiceCounterContactRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetServiceCounterContact(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'Y',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetServiceCounterContactResult> GetServiceCounterContact(GetServiceCounterContactRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetServiceCounterContact(
                pRt.pSeriverCounterRID,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetServiceCounterLogResult> SetServiceCounterLog(SetServiceCounterLogRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetServiceCounterLog(
                pXML,
                pRt.bMainCompNo,
                Utils.ParseActionType(pType),
                pRt.bToken,
                'Y',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetServiceCounterLogLstResult> GetServiceCounterLogLst(GetServiceCounterLogLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetServiceCounterLogLst(
                pRt.pCounterName,
                pRt.pDate,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetCounterLogResult> SetCounterLog(SetCounterLogRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetCounterLog(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'Y',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetCounterLogLstResult> GetCounterLogLst(GetCounterLogLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCounterLogLst(
                pRt.pCounterRID,
                pRt.pDate,
                pRt.bLangCd,
                pRt.bPageNum,
                pRt.bPageSize
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Route
        public List<SetRouteResult> SetRoute(SetRouteRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetRoute(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetRouteLstResult> GetRouteLst(GetRouteLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRouteLst(
                pRt.pRouteFrom,
                pRt.pRouteTo,
                pRt.pVehicle,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region ExpenseType
        public List<SetExpenseTypeResult> SetExpenseType(SetExpenseTypeRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetExpenseType(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetExpenseTypeLstResult> GetExpenseTypeLst(GetExpenseTypeLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetExpenseTypeLst(
                pRt.pExpenseCategory,
                pRt.pCode,
                pRt.pName,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetExpenseSubtypeResult> SetExpenseSubtype(SetExpenseSubtypeRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetExpenseSubtype(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetExpenseSubtypeLstResult> GetExpenseSubtypeLst(GetExpenseSubtypeLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetExpenseSubtypeLst(
                pRt.pExpenseTypeId,
                pRt.pCode,
                pRt.pName,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region TravelAgency
        public List<SetTravelAgencyResult> SetTravelAgency(SetTravelAgencyRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetTravelAgency(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetTravelAgencyLstResult> GetTravelAgencyLst(GetTravelAgencyLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTravelAgencyLst(
                pRt.pCode,
                pRt.pName,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region TicketCollectionPoint
        public List<SetTicketCollectionPointResult> SetTicketCollectionPoint(SetTicketCollectionPointRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetTicketCollectionPoint(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetTicketCollectionPointLstResult> GetTicketCollectionPointLst(GetTicketCollectionPointLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTicketCollectionPointLst(
                pRt.pCode,
                pRt.pName,
                pRt.pBookingType,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Person
        public List<SetPersonResult> SetPerson(SetPersonRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetPerson(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'Y',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetPersonLstResult> GetPersonLst(GetPersonLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPersonLst(
                pRt.pAgentCodeIn,
                pRt.pCName,
                pRt.pEName,
                pRt.pEnglishPinyin,
                pRt.pIDNo,
                pRt.pRole,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPerson_MasterResult> GetPerson(GetPersonRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPerson_Master(pRt.pLangCd), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPersonByAgentCodeInResult> GetPersonByAgentCodeIn(GetPersonByAgentCodeInRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPersonByAgentCodeIn(
                pRt.pAgentCodeIn
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPersonRelationshipResult> GetPersonRelationship(GetPersonRelationshipRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPersonRelationship(
                pRt.pPersonId,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPersonPreferenceResult> GetPersonPreference(GetPersonPreferenceRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPersonPreference(
                pRt.pPersonId,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPersonMemberCardResult> GetPersonMemberCard(GetPersonMemberCardRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPersonMemberCard(
                pRt.pPersonId,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetPersonTravelDocResult> SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetPersonTravelDoc(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetPersonTravelDocLstResult> GetPersonTravelDocLst(GetPersonTravelDocLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPersonTravelDocLst(
                pRt.pPersonRID,
                pRt.pIDType,
                pRt.pIDNo,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Airport
        public List<SetAirportResult> SetAirport(SetAirportRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetAirport(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetAirportLstResult> GetAirportLst(GetAirportLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAirportLst(
                pRt.pCode,
                pRt.pCName,
                pRt.pEName,
                pRt.pCity,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAirportForMasterResult> GetAirport(GetAirportRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAirportForMaster(), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Client
        public List<ActionClientSettingsResult> ActionClientSettings(ActionClientSettingRt pRt, ActionType pType, long? pPersonRid, ref long? pPersonRID, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt, "DataSet", "ActionClientSettingResult");

            var _personRID = default(long?);
            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.ActionClientSettings(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                pPersonRid,
                ref _personRID,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;
            pPersonRID = _personRID;

            return _result;
        }
        #endregion

        #region TaskSheetType 
        public List<SetTaskSheetTypeResult> SetTaskSheetType(SetTaskSheetTypeRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetTaskSheetType(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetTaskSheetTypeLstResult> GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTaskSheetTypeLst(
                pRt.pDepartmentCode,
                pRt.pParentCode,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetTaskSheetTypeResult> GetTaskSheetType(GetTaskSheetTypeRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTaskSheetType(
                pRt.pDepartmentCode,
                pRt.pCode
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetTaskSheetTypeForOption_MasterResult> GetTaskSheetTypeForOption(GetTaskSheetTypeForOptionRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTaskSheetTypeForOption_Master(
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Spa
        public List<SetSpaResult> SetSpa(SetSpaRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetSpa(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetSpaLstResult> GetSpaLst(GetSpaLstRt pRt, ref string pMsg) {
            var pHotelRID = pRt.pHotelRidXML?.Count > 0 ? string.Join(",", pRt.pHotelRidXML.Select(item => item.SelectionItem)) : string.Empty;

            var _lst = this.CRM_Get(_dc => _dc.GetSpaLst(
                pRt.pName,
                pHotelRID,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Shift
        public List<SetShiftResult> SetShift(SetShiftRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetShift(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetShiftLstResult> GetShiftLst(GetShiftLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetShiftLst(
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetShiftByDepartmentResult> GetShiftByDepartment(GetShiftByDepartmentRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetShiftByDepartment(pRt.pDepartment), pRt, ref pMsg);

            return _lst;
        }

        public List<SetShiftHandoverResult> SetShiftHandover(SetShiftHandoverRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetShiftHandover(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetShiftHandoverLstResult> GetShiftHandoverLst(GetShiftHandoverLstRt pRt, ref string pMsg) {
            var pCounterRID = pRt.pCounterRidXML?.Count > 0 ? string.Join(",", pRt.pCounterRidXML.Select(item => item.SelectionItem)) : string.Empty;
            var pStatus = pRt.pStatusXML?.Count > 0 ? string.Join(",", pRt.pCounterRidXML.Select(item => item.SelectionItem)) : string.Empty;

            var _lst = this.CRM_Get(_dc => _dc.GetShiftHandoverLst(
                pRt.pFromShiftDt,
                pRt.pToShiftDt,
                pRt.pDepartment,
                pRt.pShiftRid,
                pCounterRID,
                pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Show Ticket
        public List<SetShowResult> SetShow(SetShowRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetShow(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'Y',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetShowLstResult> GetShowLst(GetShowLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetShowLst(
                pRt.pName,
                pRt.pVenue,
                pRt.pStartDate,
                pRt.pEndDate,
                pRt.pIsFullDay,
                pRt.pContent,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetShowTicketPriceResult> SetShowTicketPrice(SetShowTicketPriceRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetShowTicketPrice(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetShowTicketPriceByShowIDResult> GetShowTicketPriceByShowID(GetShowTicketPriceByShowIDRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetShowTicketPriceByShowID(
                pRt.pShowID,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Restaurant
        public List<SetRestaurantResult> SetRestaurant(SetRestaurantRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetRestaurant(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetRestaurantLstResult> GetRestaurantLst(GetRestaurantLstRt pRt, ref string pMsg) {
            var pHotelRID = pRt.pHotelRidXML?.Count > 0 ? string.Join(",", pRt.pHotelRidXML.Select(item => item.SelectionItem)) : string.Empty;

            var _lst = this.CRM_Get(_dc => _dc.GetRestaurantLst(
                pRt.pRegion,
                pRt.pName,
                pHotelRID,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Event Code
        public List<SetEventCodeResult> SetEventCode(SetEventCodeRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetEventCode(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetEventCodeLstResult> GetEventCodeLst(GetEventCodeLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetEventCodeLst(
                pRt.pEventCode,
                pRt.pCName,
                pRt.pRegion,
                pRt.pStartDt,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        #endregion

        #region TaskSheet
        public List<GetTaskSheetLstResult> GetTaskSheetLst(GetWorkLogLstRt pRt, ref string pMsg) {
            var pCounterRID = pRt.pCounterRidXML?.Count > 0 ? string.Join(",", pRt.pCounterRidXML.Select(item => item.SelectionItem)) : string.Empty;
            var pTaskSheetStatus = pRt.pTaskSheetStatusXML?.Count > 0 ? string.Join(",", pRt.pTaskSheetStatusXML.Select(item => item.SelectionItem)) : string.Empty;

            var _lst = this.CRM_Get(_dc => _dc.GetTaskSheetLst(
                pRt.pDeptCd,
                pCounterRID,
                pRt.pRelatedAgentCodeIn,
                pRt.pFromDate,
                pRt.pToDate,
                pTaskSheetStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Voucher
        public List<SetVoucherResult> SetVoucher(SetVoucherRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetVoucher(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetVoucherLstResult> GetVoucherLst(GetVoucherLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetVoucherLst(
                pRt.pCounterRID,
                pRt.pCorpordateRID,
                pRt.pVoucherType,
                pRt.pVoucherRefNo,
                pRt.pFromVoucherRefNo,
                pRt.pToVoucherRefNo,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCompanyLineGrpLstResult> GetCompanyLineGrpLst(ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCompanyLineGrpLst(), null, ref pMsg);

            return _lst;
        }
        #endregion

        #region TravelPackageType
        public List<SetTravelPackageTypeResult> SetTravelPackageType(SetTravelPackageTypeRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetTravelPackageType(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetTravelPackageTypeLstResult> GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTravelPackageTypeLst(
                pRt.pCode,
                pRt.pName,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Event
        public List<SetEventResult> SetEvent(SetEventRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            XElement pXML = this.CastToXML(pRt.pLst);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetEvent(
                pXML,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetEventLstResult> GetEventLst(GetEventLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetEventLst(
                pRt.pName,
                pRt.pCode,
                pRt.pStartDate,
                pRt.pEndDate,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetEventResult> GetEvent(GetEventRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetEvent(
                pRt.pRowID,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region XML method
        private XElement CastToXML<T>(T pResult, string pRootName = "DataSet", string pNodeName = "Record") where T : class {
            XElement _xml = null;

            if (pResult != null) {
                var _doc = new XmlDocument();
                var _node = _doc.CreateElement(pRootName);
                _doc.AppendChild(_node);

                Set_SubAttribute(pResult, pNodeName, _doc, _node);

                _xml = XElement.Parse(_doc.InnerXml);
            }

            return _xml;
        }

        private XElement CastToXML<T>(List<T> pResultLst, string pRootName = "DataSet", string pNodeName = "Record") where T : class {
            XElement _xml = null;

            if (pResultLst?.Count > 0) {
                var _doc = new XmlDocument();
                var _node = _doc.CreateElement(pRootName);
                _doc.AppendChild(_node);

                Set_SubAttribute(pResultLst, pNodeName, _doc, _node);

                _xml = XElement.Parse(_doc.InnerXml);
            }

            return _xml;
        }

        private void Set_SubAttribute<T>(T _rec, string pElementName, XmlDocument _xdoc, XmlNode _rootNode) where T : class {
            var _tp = Activator.CreateInstance(typeof(T)).GetType().GetProperties().Where(ps => ps.CanWrite);

            XmlNode _recNode = _xdoc.CreateElement(pElementName);

            foreach (var _fld in _tp) {
                if (_fld.GetValue(_rec, null) != null) {
                    if (_fld.GetValue(_rec, null) is SetClientInfoResult) {
                        Set_SubAttribute((SetClientInfoResult)_fld.GetValue(_rec, null), "SetClientInfoResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetClientTravelDocInfoResult>) {
                        Set_SubAttribute((List<SetClientTravelDocInfoResult>)_fld.GetValue(_rec, null), "SetClientTravelDocInfoResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetPersonMemberCardResult>) {
                        Set_SubAttribute((List<SetPersonMemberCardResult>)_fld.GetValue(_rec, null), "SetPersonMemberCardResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetPersonPreferenceResult>) {
                        Set_SubAttribute((List<SetPersonPreferenceResult>)_fld.GetValue(_rec, null), "SetPersonPreferenceResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetPersonRelationshipResult>) {
                        Set_SubAttribute((List<SetPersonRelationshipResult>)_fld.GetValue(_rec, null), "SetPersonRelationshipResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetRoomAllotmentResult) {
                        Set_SubAttribute((SetRoomAllotmentResult)_fld.GetValue(_rec, null), "SetRoomAllotmentResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetServiceCounterAllotmentResult>) {
                        Set_SubAttribute((List<SetServiceCounterAllotmentResult>)_fld.GetValue(_rec, null), "SetServiceCounterAllotmentResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetAllotmentHotelResult) {
                        Set_SubAttribute((SetAllotmentHotelResult)_fld.GetValue(_rec, null), "SetAllotmentHotelResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetAllotmentHotelDtlResult>) {
                        Set_SubAttribute((List<SetAllotmentHotelDtlResult>)_fld.GetValue(_rec, null), "SetAllotmentHotelDtlResult", _xdoc, _rootNode);
                    } else {
                        _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                    }
                }
            }

            _rootNode.AppendChild(_recNode);
        }

        private void Set_SubAttribute<T>(List<T> pList, string pElementName, XmlDocument _xdoc, XmlNode _rootNode) where T : class {
            var _tp = Activator.CreateInstance(typeof(T)).GetType().GetProperties().Where(ps => ps.CanWrite);

            pList?.ForEach(_rec => {
                XmlNode _recNode = _xdoc.CreateElement(pElementName);

                foreach (var _fld in _tp) {
                    if (_fld.GetValue(_rec, null) != null) {
                        if (_fld.GetValue(_rec, null) is SetServiceCounterContactResult) {
                            Set_SubAttribute((SetServiceCounterContactResult)_fld.GetValue(_rec, null), "pServiceCounterContactResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetAllotmentHotelDtlResult) {
                            Set_SubAttribute((SetAllotmentHotelDtlResult)_fld.GetValue(_rec, null), "SetAllotmentHotelDtlResult", _xdoc, _rootNode);
                        } else {
                            _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                        }
                    }
                }

                _rootNode.AppendChild(_recNode);
            });
        }

        private XmlAttribute Get_Attribute(XmlDocument _xdoc, object _rec, System.Reflection.PropertyInfo _fld) {
            XmlAttribute _attribute = _xdoc.CreateAttribute(_fld.Name);

            if (_fld.GetValue(_rec, null) is DateTime) {
                _attribute.Value = ((DateTime)_fld.GetValue(_rec, null)).ToString(ConstantString.STR_DATETIME_LONG);
            } else if (_fld.GetValue(_rec, null) is Byte[]) {
                _attribute.Value = (_fld.GetValue(_rec, null) as Byte[] == null) ? null : Convert.ToBase64String(_fld.GetValue(_rec, null) as Byte[]);
            } else {
                _attribute.Value = _fld.GetValue(_rec, null).ToString();
            }

            return _attribute;
        }
        #endregion
    }
}