using CRM.Data.Helpers;
using CRM.Data.Infos.Master;
using CRM.Data.RequestModels.Master;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Master;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using System;
using System.Linq;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "CRMService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select CRMService.svc or CRMService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class MasterService : IMasterService {

        #region 部門組別管理

        public GetDepartmentRp GetDepartment() {
            GetDepartmentRp _rp = new GetDepartmentRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetDepartment(ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTeamMemberListRp GetTeamMembers(GetTeamMemberListRt pRt) {
            GetTeamMemberListRp _rp = new GetTeamMemberListRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTeamMemberList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetNonTeamMemberListRp GetNonTeamMembers(GetNonTeamMemberListRt pRt) {
            GetNonTeamMemberListRp _rp = new GetNonTeamMemberListRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetNonTeamMemberList(pRt, ref _msg).ToList();
                //_rp.wRecordCount = _rp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTeamRp SetTeam(SetTeamRt pRt, ActionType type) {
            SetTeamRp _rp = new SetTeamRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetTeam(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTeamMemberRp SetTeamMember(SetTeamMemberRt pRt, ActionType type) {
            SetTeamMemberRp _rp = new SetTeamMemberRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetTeamMember(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region 證件簽發地管理        
        public SetPassportIssuedCountryRp SetPassportIssuedCountry(SetPassportIssuedCountryRt pRt, ActionType type) {
            SetPassportIssuedCountryRp _rp = new SetPassportIssuedCountryRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetPassportIssuedCountry(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region ParentChild            

        public SetParentChildRp SetParentChild(SetParentChildRt pRt, ActionType type) {
            SetParentChildRp _rp = new SetParentChildRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetParentChild(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region HotelRoomPricing
        public GetHotelRoomPricingRp GetHotelRoomPricing(GetHotelRoomPricingRt pRt) {
            GetHotelRoomPricingRp _rp = new GetHotelRoomPricingRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetHotelRoomPricing(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetHotelRoomPricingRp SetHotelRoomPricing(SetHotelRoomPricingRt pRt, ActionType type) {
            SetHotelRoomPricingRp _rp = new SetHotelRoomPricingRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetHotelRoomPricing(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region 消費券記錄管理

        #region 消費券記錄管理
        public GetLookupByLangCdRp GetLookupByLangCd(GetCounterRt pRt) {
            GetLookupByLangCdRp _rp = new GetLookupByLangCdRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetLookupByLangCd(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        public GetLookUpRp GetLookUp(GetLookUpRt pRt) {
            GetLookUpRp _rp = new GetLookUpRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetLookUp(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetLookUpRp SetLookUp(SetLookUpRt pRt, ActionType type) {
            SetLookUpRp _rp = new SetLookUpRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetLookUp(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetLookupTypeRp GetLookupType() {
            GetLookupTypeRp _rp = new GetLookupTypeRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetLookupType(ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region ExpenseType

        public SetExpenseTypeRp SetExpenseType(SetExpenseTypeRt pRt, ActionType type) {
            SetExpenseTypeRp _rp = new SetExpenseTypeRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetExpenseType(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetExpenseTypeRp GetExpenseType(GetExpenseTypeRt pRt) {
            GetExpenseTypeRp _rp = new GetExpenseTypeRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetExpenseType(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region Service Counter
        public ActionStrCounterRp ActionServiceCounter(ActionStrCounterRt pRt, ActionType type) {
            ActionStrCounterRp _rp = new ActionStrCounterRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                long? wServiceCounterRid = 0;
                _rp.wLst = _info.ActionServiceCounter(pRt, type, ref wServiceCounterRid, ref _ErrCode, ref _msg);
                _rp.wServiceCounterRowID = wServiceCounterRid.HasValue ? wServiceCounterRid.Value : 0; ;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetServiceCounterRp GetServiceCounter(GetServiceCounterRt pRt, string pwLangCd) {
            GetServiceCounterRp _rp = new GetServiceCounterRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetServiceCounter(pRt, pwLangCd, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetServiceCounterRp SetServiceCounter(SetServiceCounterRt pRt, ActionType type) {
            SetServiceCounterRp _rp = new SetServiceCounterRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetServiceCounter(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Service Counter Log
        public GetServiceCounterLogLstRp GetServiceCounterLogLst(GetServiceCounterLogLstRt pRt, string pwLangCd) {
            GetServiceCounterLogLstRp _rp = new GetServiceCounterLogLstRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetCounterLogSheet(pRt, pwLangCd, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetServiceCounterLogDtRp GetServiceCounterLogDt(GetServiceCounterLogDtRt pRt, string pwLangCd) {
            GetServiceCounterLogDtRp _rp = new GetServiceCounterLogDtRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetCounterLogLst(pRt, pwLangCd, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region ServiceCounterContact
        public GetServiceCounterContactRp GetServiceCounterContact(GetServiceCounterContactRt pRt, string pwLangCd) {
            GetServiceCounterContactRp _rp = new GetServiceCounterContactRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetServiceCounterContact(pRt, pwLangCd, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        #endregion

        #region Route

        public SetRouteRp SetRoute(SetRouteRt pRt, ActionType type) {
            SetRouteRp _rp = new SetRouteRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetRoute(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRouteRp GetRoute(GetRouteRt pRt) {
            GetRouteRp _rp = new GetRouteRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetRoute(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Department Team
        public GetDepartmentTeamRp GetDepartmentTeam(GetDepartmentTeamRt pRt) {
            GetDepartmentTeamRp _rp = new GetDepartmentTeamRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetDepartmentTeam(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetDepartmentTeamRp SetDepartmentTeam(SetDepartmentTeamRt pRt, ActionType type) {
            SetDepartmentTeamRp _rp = new SetDepartmentTeamRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetDepartmentTeam(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion Department Team

        #region TravelAgency
        public GetTravelAgencyRp GetTravelAgency(GetTravelAgencyRt pRt) {
            GetTravelAgencyRp _rp = new GetTravelAgencyRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTravelAgency(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt pRt, ActionType type) {
            SetTravelAgencyRp _rp = new SetTravelAgencyRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetTravelAgency(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region TicketCollectionPoint

        public SetTicketCollectionPointRp SetTicketCollectionPoint(SetTicketCollectionPointRt pRt, ActionType type) {
            SetTicketCollectionPointRp _rp = new SetTicketCollectionPointRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetTicketCollectionPoint(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt) {
            GetTicketCollectionPointRp _rp = new GetTicketCollectionPointRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTicketCollectionPoint(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region Person
        public SetPersonRp SetPerson(SetPersonRt pRt, ActionType type) {
            SetPersonRp _rp = new SetPersonRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetPerson(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPersonRp GetPerson(GetPersonRt pRt) {
            GetPersonRp _rp = new GetPersonRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetPerson(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPersonAuthRp GetPeronAuth(GetPersonRt pRt) {
            GetPersonAuthRp response = new GetPersonAuthRp();
            string msg = string.Empty;
            try {
                MasterInfo info = new MasterInfo();
                response.wLst = info.GetPersonAuth(pRt, out msg);
                response.wRecordCount = response.wLst?.Count;
                response.msg = msg;
            } catch (Exception e) {
                response.msg = $"{e.Message}{msg}";
                response.wLst = null;
                response.wRecordCount = null;
            }

            return response;
        }
        #endregion

        #region PersonTravelDoc

        public SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType type) {
            SetPersonTravelDocRp _rp = new SetPersonTravelDocRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetPersonTravelDoc(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetPersonTravelDocRp GetPersonTravelDoc(GetPersonTravelDocRt pRt) {
            GetPersonTravelDocRp _rp = new GetPersonTravelDocRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetPersonTravelDoc(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region ExpenseSubtype
        public SetExpenseSubtypeRp SetExpenseSubtype(SetExpenseSubtypeRt pRt, ActionType type) {
            SetExpenseSubtypeRp _rp = new SetExpenseSubtypeRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetExpenseSubtype(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetExpenseSubtypeRp GetExpenseSubtype(GetExpenseSubtypeRt pRt) {
            GetExpenseSubtypeRp _rp = new GetExpenseSubtypeRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetExpenseSubtype(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region RouteTicket
        public GetRouteTicketRp GetRouteTicket(GetRouteTicketRt pRt) {
            GetRouteTicketRp _rp = new GetRouteTicketRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetRouteTicket(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetRouteTicketRp SetRouteTicket(SetRouteTicketRt pRt, ActionType type) {
            SetRouteTicketRp _rp = new SetRouteTicketRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetRouteTicket(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Airport
        public GetAirportRp GetAirport(GetAirportRt pRt) {
            GetAirportRp _rp = new GetAirportRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetAirport(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetAirportRp SetAirport(SetAirportRt pRt, ActionType type) {
            SetAirportRp _rp = new SetAirportRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetAirport(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Hotel
        public SetHotelRp SetHotel(SetHotelRt pRt, ActionType type) {
            SetHotelRp _rp = new SetHotelRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetHotel(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetHotelRp GetHotel(GetHotelRt pRt) {
            GetHotelRp _rp = new GetHotelRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetHotel(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion
        #region HotelRoom
        public GetHotelRoomRp GetHotelRoom(GetHotelRoomRt pRt) {
            GetHotelRoomRp _rp = new GetHotelRoomRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetHotelRoom(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region HotelRoom
        public SetHotelRoomRp SetHotelRoom(SetHotelRoomRt pRt, ActionType type) {
            SetHotelRoomRp _rp = new SetHotelRoomRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetHotelRoom(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region RoomAllotment
        public ActionRoomAllotRp ActionRoomAllotment(ActionRoomAllotRt pRt, ActionType type) {
            ActionRoomAllotRp _rp = new ActionRoomAllotRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            long? _RoomAllotmentNameRid = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.ActionRoomAllotment(pRt, type, ref _RoomAllotmentNameRid, ref _ErrCode, ref _msg);
                _rp.pRoomAllotmentNameRid = _RoomAllotmentNameRid;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetRoomAllotmentRp GetRoomAllotment(GetRoomAllotmentRt pRt) {
            GetRoomAllotmentRp _rp = new GetRoomAllotmentRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetRoomAllotment(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region RoomAllotmentQuantity
        public ActionAllotHotelRp ActionAllotmentHotel(ActionAllotmentHotelRt pRt, ActionType type) {
            ActionAllotHotelRp _rp = new ActionAllotHotelRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                long? pAllotmentHotelRid = 0;
                if (pRt.pResult != null && pRt.pResult.pAllotmentHotelResult != null) {
                    pAllotmentHotelRid = pRt.pResult.pAllotmentHotelResult.RowID;
                }
                _rp.wLst = _info.ActionAllotmentHotel(pRt, type, ref _ErrCode, ref _msg, ref pAllotmentHotelRid);
                _rp.wAllotmentHotelRid = pAllotmentHotelRid.HasValue ? pAllotmentHotelRid.Value : 0;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        #endregion

        #region RoomAllotmentQuantity
        public GetAllotmentHotelRp GetAllotmentHotel(GetAllotmentHotelRt pRt) {
            GetAllotmentHotelRp _rp = new GetAllotmentHotelRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetAllotmentHotel(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region RoomAllotmentQuantityDtl
        public GetAllotmentHotelDtlRp GetAllotmentHotelDtl(GetAllotmentHotelDtlRt pRt) {
            GetAllotmentHotelDtlRp _rp = new GetAllotmentHotelDtlRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetAllotmentHotelDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region ActionClientSettings
        public ActionClientSettingRp ActionClientSettings(ActionClientSettingRt pRt, ActionType type) {
            ActionClientSettingRp _rp = new ActionClientSettingRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                long? personId = 0;
                _rp.wLst = _info.ActionClientSettings(pRt, type, pRt.pResult.pClientInfoResult.RowID, ref personId, ref _ErrCode, ref _msg);
                _rp.wPersonRowID = personId.HasValue ? personId.Value : 0; ;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        #endregion

        #region TaskSheetType
        public GetTaskSheetTypeLstRp GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt) {
            GetTaskSheetTypeLstRp _rp = new GetTaskSheetTypeLstRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTaskSheetTypeLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        public GetTaskSheetTypeRp GetTaskSheetType(GetTaskSheetTypeRt pRt) {
            GetTaskSheetTypeRp _rp = new GetTaskSheetTypeRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTaskSheetType(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetTaskSheetTypeRp SetTaskSheetType(SetTaskSheetTypeRt pRt, ActionType type) {
            SetTaskSheetTypeRp _rp = new SetTaskSheetTypeRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.WLst = _info.SetTaskSheetType(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.WLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.WLst = null;
            }
            return _rp;
        }
        #endregion
        #region Show Ticket Setting

        public SetShowTicketPriceRp SetShowTicketPrice(SetShowTicketPriceRt pRt, ActionType type) {
            SetShowTicketPriceRp _rp = new SetShowTicketPriceRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetShowTicketPrice(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetShowDetailsRp SetShowDetails(SetShowDetailsRt pRt, ActionType type) {
            SetShowDetailsRp _rp = new SetShowDetailsRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            long? showId = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetShowDetails(pRt, type, ref _ErrCode, ref _msg, ref showId);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                if (_msg.Equals("OK")) {
                    _rp.pShowId = showId == null ? 0 : (long)showId;
                }
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetShowRp GetShow(GetShowRt pRt) {
            GetShowRp _rp = new GetShowRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetShow(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region Spa Settings

        public GetSpaDetailRp GetSpaDetail(GetSpaDetailRt pRt) {
            GetSpaDetailRp _rp = new GetSpaDetailRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.WLst = _info.GetSpaDetail(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.WLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.WLst = null;
            }

            return _rp;
        }
        public SetSpaDetailRp SetSpaDetail(SetSpaDetailRt pRt, ActionType type) {
            SetSpaDetailRp _rp = new SetSpaDetailRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.WLst = _info.SetSpaDetail(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.WLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.WLst = null;
            }
            return _rp;
        }

        #endregion

        #region Shift Details
        public SetShiftDetailsRp SetShiftDetails(SetShiftDetailsRt pRt, ActionType type) {
            SetShiftDetailsRp _rp = new SetShiftDetailsRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.WLst = _info.SetShiftDetails(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.WLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.WLst = null;
            }
            return _rp;
        }
        public GetShiftDetailsRp GetShiftDetails(GetShiftDetailsRt pRt) {
            GetShiftDetailsRp _rp = new GetShiftDetailsRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetShiftDetails(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Shift Handover
        public GetShiftHandoverRp GetShiftHandover(GetShiftHandoverRt pRt) {
            GetShiftHandoverRp _rp = new GetShiftHandoverRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetShiftHandover(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetShiftPeriodByDepartmentRp GetShiftPeriodByDepartment(GetShiftPeriodByDepartmentRt pRt) {
            GetShiftPeriodByDepartmentRp _rp = new GetShiftPeriodByDepartmentRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetShiftPeriodByDepartment(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetShiftHandoverDetailsRp SetShiftHandoverDetails(SetShiftHandoverDetailsRt pRt, ActionType type) {
            SetShiftHandoverDetailsRp _rp = new SetShiftHandoverDetailsRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.WLst = _info.SetShiftHandoverDetails(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.WLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.WLst = null;
            }
            return _rp;
        }
        #endregion

        #region Restaurant Setting

        public SetRestaurantSettingRp SetRestaurantSetting(SetRestaurantSettingRt pRt, ActionType pType) {
            SetRestaurantSettingRp _rp = new SetRestaurantSettingRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.rLst = _info.SetRestaurantSetting(pRt, pType, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.rLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.rLst = null;
            }
            return _rp;
        }


        #endregion

        #region Show Ticket settings

        //public GetShowRp GetShow(GetShowRt pRt) {
        //    GetShowRp _rp = new GetShowRp();
        //    string _msg = String.Empty;
        //    try {
        //        MasterInfo _info = new MasterInfo();
        //        _rp.wLst = _info.GetShow(pRt, ref _msg).ToList();
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }
        //    return _rp;
        //}

        public GetShowTicketPriceByShowIDRp GetShowTicketPriceByShowID(GetShowTicketPriceByShowIDRt pRt) {
            GetShowTicketPriceByShowIDRp _rp = new GetShowTicketPriceByShowIDRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetShowTicketPriceByShowID(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region PersonMemberCard 
        public GetPersonMemberCardRp GetPersonMemberCard(GetPersonMemberCardRt pRt) {
            GetPersonMemberCardRp _rp = new GetPersonMemberCardRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetPersonMemberCard(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region PersonPreference  
        public GetPersonPreferenceRp GetPersonPreference(GetPersonPreferenceRt pRt) {
            GetPersonPreferenceRp _rp = new GetPersonPreferenceRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetPersonPreference(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region PersonRelationship     
        public GetPersonRelationshipRp GetPersonRelationship(GetPersonRelationshipRt pRt) {
            GetPersonRelationshipRp _rp = new GetPersonRelationshipRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetPersonRelationship(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region  PreferanceType
        public GetPreferenceTypeRp GetPreferenceType(GetPreferenceTypeRt pRt) {
            GetPreferenceTypeRp _rp = new GetPreferenceTypeRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetPreferenceType(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region PreferanceSubType
        public GetPreferenceSubtypeRp GetPreferenceSubtype(GetPreferenceSubtypeRt pRt) {
            GetPreferenceSubtypeRp _rp = new GetPreferenceSubtypeRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetPreferenceSubtype(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region RoomAllotmentServiceCounter
        public GetRoomAllotmentServiceCounterRp GetRoomAllotmentServiceCounter(GetRoomAllotmentServiceCounterRt pRt) {
            GetRoomAllotmentServiceCounterRp _rp = new GetRoomAllotmentServiceCounterRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetRoomAllotmentServiceCounter(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Event Code
        public GetEventCodeRp GetEventCode(GetEventCodeRt pRt) {
            GetEventCodeRp _rp = new GetEventCodeRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetEventCode(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetEventCodeRp SetEventCode(SetEventCodeRt pRt, ActionType type) {
            SetEventCodeRp _rp = new SetEventCodeRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.WLst = _info.SetEventCode(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.WLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.WLst = null;
            }
            return _rp;
        }
        #endregion

        #region Work Log
        public GetWorkLogRp GetWorkLog(GetWorkLogRt pRt) {
            GetWorkLogRp response = new GetWorkLogRp();
            string msg = string.Empty;
            try {

                MasterInfo info = new MasterInfo();
                response.wLst = info.GetTaskSheetLst(pRt, out msg);
                response.wRecordCount = response.wLst?.Count;
                response.msg = msg;

            } catch (Exception e) {
                response.msg = $"{e.Message}{msg}";
                response.wLst = null;
                response.wRecordCount = null;
            }

            return response;
        }

        public GetRptTaskSheetRp GetRptTaskSheet(GetRptTaskSheetRt pRt) {
            var response = new GetRptTaskSheetRp();
            try {
                string msg;
                var info = new MasterInfo();
                response.pData = info.GetRptTaskSheet(pRt, out msg);
                response.msg = msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "MasterService_GetRptTaskSheet", _re, _exParam);
                response.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "MasterService_GetRptTaskSheet", _ex, _exParam);
                response.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                response.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return response;
        }
        #endregion

        #region GetPersonAuthByAgentCodeIn
        public GetPersonAuthByAgentCodeInRp GetPersonAuthByAgentCodeIn(GetPersonAuthByAgentCodeInRt pRt) {
            GetPersonAuthByAgentCodeInRp _rp = new GetPersonAuthByAgentCodeInRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetPersonAuthByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Counter Log
        public SetCounterLogRp SetCounterLog(SetCounterLogRt pRt, ActionType type) {
            SetCounterLogRp response = new SetCounterLogRp();
            string msg = String.Empty;
            int? errorCode = 0;
            try {
                MasterInfo info = new MasterInfo();
                response.wLst = info.SetCounterLog(pRt, type, ref errorCode, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
                response.ErrCode = errorCode;
                response.msg = msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }
        #endregion

        #region Agent/Auth
        public GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt rt) {
            GetAgentAuthList_ByAgentCodeInForPassengerRp _rp = new GetAgentAuthList_ByAgentCodeInForPassengerRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetAgentAuthList_ByAgentCodeInForPassenger(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region Document
        public SetDocumentRp CRMSetDocument(SetDocumentRt pRt) {
            SetDocumentRp _rp = new SetDocumentRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.CRMSetDocument(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDocumentByRowIDRp GetCRMDocumentByRowID(GetDocumentByRowIDRt pRt) {
            GetDocumentByRowIDRp _rp = new GetDocumentByRowIDRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetCRMDocumentByRowID(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Restaurant Settings

        public GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt) {
            GetRestaurantSettingByNameRp _rp = new GetRestaurantSettingByNameRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetRestaurantSettingByName(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetRestaurantSettingsRp GetRestaurantSettings(GetRestaurantSettingsRt pRt) {
            GetRestaurantSettingsRp _rp = new GetRestaurantSettingsRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetRestaurantSettings(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region Voucher
        public GetVoucherRp GetVoucher(GetVoucherRt pRt) {
            GetVoucherRp _rp = new GetVoucherRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetVoucher(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;

        }

        public SetVoucherRp SetVoucher(SetVoucherRt pRt, ActionType type) {
            SetVoucherRp _rp = new SetVoucherRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetVoucher(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region RollysMary Company Line Group
        public GetCmpLineGrpRp GetCmpyLineGrp() {
            GetCmpLineGrpRp _rp = new GetCmpLineGrpRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetCmpyLineGrp(ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Booking
        public GetComplaintRp GetComplaint(GetComplaintRt pRt) {
            var response = new GetComplaintRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetComplaint(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingRp GetBooking(GetBookingRt pRt) {
            var response = new GetBookingRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBooking(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetRoomBookingRefNoByRidRp GetRoomBookingRefNoByRid(GetRoomBookingRefNoByRidRt pRt) {
            var response = new GetRoomBookingRefNoByRidRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetRoomBookingRefNoByRid(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetAdditionalExpensesByRowIdRp GetAdditionalExpensesByRowId(GetAdditionalExpensesByRowIdRt pRt) {
            var response = new GetAdditionalExpensesByRowIdRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetAdditionalExpensesByRowId(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetAdditionalExpenseRp GetAdditionalExpense(GetAdditionalExpenseRt pRt) {
            var response = new GetAdditionalExpenseRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetAdditionalExpense(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetCheckInServiceRp GetCheckInService(GetCheckInServiceRt pRt) {
            var response = new GetCheckInServiceRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetCheckInService(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingFerryRp GetBookingFerry(GetBookingFerryRt pRt) {
            var response = new GetBookingFerryRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBookingFerry(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingHeliRp GetBookingHeli(GetBookingHeliRt pRt) {
            var response = new GetBookingHeliRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBookingHeli(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingHotelByBookingRidRp GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt) {
            var response = new GetBookingHotelByBookingRidRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBookingHotelByBookingRid(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingLeadingRp GetBookingLeading(GetBookingLeadingRt pRt) {
            var response = new GetBookingLeadingRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBookingLeading(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingPickUpRp GetBookingPickUp(GetBookingPickUpRt pRt) {
            var response = new GetBookingPickUpRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBookingPickUp(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingPrivatePlaneRp GetBookingPrivatePlane(GetBookingPrivatePlaneRt pRt) {
            var response = new GetBookingPrivatePlaneRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBookingPrivatePlane(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingRestaurantRp GetBookingRestaurant(GetBookingRestaurantRt pRt) {
            var response = new GetBookingRestaurantRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBookingRestaurant(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingShowTicketRp GetBookingShowTicket(GetShowTicketBookingLstRt pRt) {
            var response = new GetBookingShowTicketRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBookingShowTicket(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingTourGuideRp GetBookingTourGuide(GetBookingTourGuideRt pRt) {
            var response = new GetBookingTourGuideRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBookingTourGuide(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingTravelPackageRp GetBookingTravelPackage(GetBookingTravelPackageRt pRt) {
            var response = new GetBookingTravelPackageRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBookingTravelPackage(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetBookingVisaRp GetBookingVisa(GetBookingVisaRt pRt) {
            var response = new GetBookingVisaRp();
            string msg = string.Empty;

            try {
                var info = new MasterInfo();
                response.wLst = info.GetBookingVisa(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }
        #endregion

        #region edit serverCounter status for ecounterLog
        public SetServerCounterLogRp SetServerCounterLog(SetServiceCounterLogRt pRt, ActionType type) {
            SetServerCounterLogRp response = new SetServerCounterLogRp();
            string msg = String.Empty;
            int? errorCode = 0;
            try {
                MasterInfo info = new MasterInfo();
                response.wLst = info.SetServerCounterLog(pRt, type, ref errorCode, ref msg).ToList();
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
                response.ErrCode = errorCode;
                response.msg = msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }
        #endregion

        #region Hotel Booking Request
        public GetHotelBookingRequestRp GetHotelBookingRequest(GetHotelBookingRequestRt pRt) {
            var response = new GetHotelBookingRequestRp();
            string msg = string.Empty;
            try {
                var infor = new MasterInfo();
                response.wLst = infor.GetHotelBookingRequest(pRt, ref msg).ToList();
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = $"{e.Message}{msg}";
                response.wLst = null;
            }

            return response;
        }

        public GetHotelRequestDtlByRidRp GetHotelRequestDtlByRid(GetHotelRequestDtlByRidRt pRt) {
            GetHotelRequestDtlByRidRp _rp = new GetHotelRequestDtlByRidRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetHotelRequestDtlByRid(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region TravelPackageType
        public GetTravelPackageTypeRp GetTravelPackageType(GetTravelPackageTypeRt pRt) {
            GetTravelPackageTypeRp _rp = new GetTravelPackageTypeRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTravelPackageType(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetTravelPackageTypeRp SetTravelPackageType(SetTravelPackageTypeRt pRt, ActionType type) {
            SetTravelPackageTypeRp _rp = new SetTravelPackageTypeRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.WLst = _info.SetTravelPackageType(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.WLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.WLst = null;
            }
            return _rp;
        }
        #endregion

        #region Event
        public GetEventLstRp GetEventLst(GetEventLstRt pRt) {
            GetEventLstRp _rp = new GetEventLstRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetEventLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetEventRp GetEvent(GetEventRt pRt) {
            GetEventRp _rp = new GetEventRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetEvent(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetEventRp SetEvent(SetEventRt pRt, ActionType type) {
            SetEventRp _rp = new SetEventRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.WLst = _info.SetEvent(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.WLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.WLst = null;
            }
            return _rp;
        }
        #endregion
    }
}
