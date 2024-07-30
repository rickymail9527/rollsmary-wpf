using CRM.Data.Infos.Share;
using CRM.Data.RequestModels.Share;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "ShareService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select CRMService.svc or ShareService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class ShareService : IShareService {

        #region Route
        public GetRoute_ShareRp GetRoute(GetRoute_ShareRt pRt) {
            GetRoute_ShareRp _rp = new GetRoute_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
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

        #region PersonTravelDoc
        public GetPersonTravelDoc_ShareRp GetPersonTravelDoc(GetPersonTravelDoc_ShareRt pRt) {
            GetPersonTravelDoc_ShareRp _rp = new GetPersonTravelDoc_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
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

        #region TicketCollectionPoint
        public GetTicketCollectionPoint_ShareRp GetTicketCollectionPoint(GetTicketCollectionPoint_ShareRt pRt) {
            GetTicketCollectionPoint_ShareRp _rp = new GetTicketCollectionPoint_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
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

        #region Voucher
        public GetVoucher_ShareRp GetVoucher(GetVoucher_ShareRt pRt) {
            GetVoucher_ShareRp _rp = new GetVoucher_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetVoucher(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;

        }

        public SetVoucher_ShareRp SetVoucher(SetVoucher_ShareRt pRt, ActionType type) {
            SetVoucher_ShareRp _rp = new SetVoucher_ShareRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                ShareInfo _info = new ShareInfo();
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
        public GetCmpLineGrp_ShareRp GetCmpyLineGrp() {
            GetCmpLineGrp_ShareRp _rp = new GetCmpLineGrp_ShareRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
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

        #region mUSER
        public GetMUsr_ById_ShareRp GetMUsr_ById(GetMUsr_ById_ShareRt pRt) {
            GetMUsr_ById_ShareRp _rp = new GetMUsr_ById_ShareRp();

            string _msg = string.Empty;

            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetMUsr_ById(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Agent/Auth
        public GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt) {
            GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp _rp = new GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp();

            string _msg = String.Empty;

            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetAgentAuthList_ByAgentCodeInForPassenger(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Hotel

        public GetHotel_ShareRp GetHotel(GetHotel_ShareRt pRt) {
            GetHotel_ShareRp _rp = new GetHotel_ShareRp();

            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetHotel(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #region RoomAllotment
        public GetRoomAllotment_ShareRp GetRoomAllotment(GetRoomAllotment_ShareRt pRt) {
            GetRoomAllotment_ShareRp _rp = new GetRoomAllotment_ShareRp();

            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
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

        #endregion

        #region Agent Auth
        public GetAgentAuthList_AgentCode_ShareRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCode_ShareRt pRt) {
            GetAgentAuthList_AgentCode_ShareRp _rp = new GetAgentAuthList_AgentCode_ShareRp();

            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetAgentAuthList_ByAgentCode(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentAuthList_ByCName_ShareRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCName_ShareRt pRt) {
            GetAgentAuthList_ByCName_ShareRp _rp = new GetAgentAuthList_ByCName_ShareRp();

            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetAgentAuthList_ByCName(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentAuthLists_ShareRp GetAgentAuthLists(string pwLangCd) {
            GetAgentAuthLists_ShareRp _rp = new GetAgentAuthLists_ShareRp();

            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetAgentAuthLists(pwLangCd, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentAuthListDtl_ByAgentCodeIn_ShareRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeIn_ShareRt pRt) {
            GetAgentAuthListDtl_ByAgentCodeIn_ShareRp _rp = new GetAgentAuthListDtl_ByAgentCodeIn_ShareRp();

            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetAgentAuthListDtl_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region Service Counter Dept users
        public GetUsers_ByDept_ShareRp GetUsers_ByDept(GetUsers_ByDept_ShareRt pRt) {
            GetUsers_ByDept_ShareRp _rp = new GetUsers_ByDept_ShareRp();

            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetUsers_ByDept(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUserByRowIdRp GetUserByRowId(GetUserByRowIdRt pRt) {
            var _rp = new GetUserByRowIdRp();
            string _msg = string.Empty;

            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetUserByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = (e.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region Document
        public SetDocument_ShareRp SetCRMDocument(SetDocument_ShareRt pRt) {
            var response = new SetDocument_ShareRp();
            string msg = string.Empty;
            int? errCode = 0;

            try {
                var info = new ShareInfo();
                response.wLst = info.SetDocument(pRt, ref errCode, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.ErrCode = errCode;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetDocumentByRowId_ShareRp GetCRMDocumentByRowID(GetDocumentByRowId_ShareRt pRt) {
            var response = new GetDocumentByRowId_ShareRp();
            string msg = string.Empty;

            try {
                var info = new ShareInfo();
                response.wLst = info.GetDocumentByRowId(pRt, ref msg).ToList();
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }
        #endregion

        #region Show Ticket settings

        public GetShow_ShareRp GetShow(GetShow_ShareRt pRt) {
            GetShow_ShareRp _rp = new GetShow_ShareRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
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

        #region Shift
        public GetShiftDetails_ShareRp GetShiftDetails(GetShiftDetails_ShareRt pRt) {
            GetShiftDetails_ShareRp _rp = new GetShiftDetails_ShareRp();

            string _msg = String.Empty;

            try {
                var _info = new ShareInfo();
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

        #region Uc Task Sheet 工作日誌
        public GetTaskSheetLst_Base_ShareRp GetTaskSheetLst_Base(GetTaskSheetLst_Base_ShareRt pRt) {
            GetTaskSheetLst_Base_ShareRp _rp = new GetTaskSheetLst_Base_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetTaskSheetLst_Base(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetTaskSheet_ShareRp GetTaskSheet(GetTaskSheet_ShareRt rt) {
            GetTaskSheet_ShareRp _rp = new GetTaskSheet_ShareRp();

            string _msg = String.Empty;

            try {

                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetTaskSheet(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.Share.GetTaskSheetTypeLst_ShareRp GetTaskSheetTypeLst(Data.RequestModels.Share.GetTaskSheetTypeLst_ShareRt pRt) {
            ResponseModels.Share.GetTaskSheetTypeLst_ShareRp _rp = new ResponseModels.Share.GetTaskSheetTypeLst_ShareRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetTaskSheetTypeLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetTaskSheet_ShareRp SetTaskSheet(SetTaskSheet_ShareRt pRt, ActionType type) {
            SetTaskSheet_ShareRp _rp = new SetTaskSheet_ShareRp();

            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {

                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.SetTaskSheet(pRt, type, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.Share.GetTaskSheetType_ShareRp GetTaskSheetType(Data.RequestModels.Share.GetTaskSheetType_ShareRt pRt) {
            ResponseModels.Share.GetTaskSheetType_ShareRp _rp = new ResponseModels.Share.GetTaskSheetType_ShareRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetTaskSheetType(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetTaskSheetUsr_ShareRp SetTaskSheetUsr(SetTaskSheetUsr_ShareRt pRt, ActionType type) {
            GetTaskSheetUsr_ShareRp _rp = new GetTaskSheetUsr_ShareRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {

                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.SetTaskSheetUsr(pRt, type, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTaskSheetUsrLstRp GetTaskSheetUsrLst(GetTaskSheetUsrLstRt pRt) {
            GetTaskSheetUsrLstRp _rp = new GetTaskSheetUsrLstRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetTaskSheetUsrLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        #endregion

        #region Restaurant Settings

        public GetRestaurantSettingByName_ShareRp GetRestaurantSettingByName(GetRestaurantSettingByName_ShareRt pRt) {
            GetRestaurantSettingByName_ShareRp _rp = new GetRestaurantSettingByName_ShareRp();
            string _msg = String.Empty;

            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetRestaurantSettingByName(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region Account Owner/Authorizer

        public GetDeptFollowUser_ShareRp GetDeptFollowUsers(GetDeptFollowUser_ShareRt pRt) {
            GetDeptFollowUser_ShareRp _rp = new GetDeptFollowUser_ShareRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetDeptFollowUser(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region Travel Package

        public GetTravelPackageList_ShareRp GetTravelPackageList(GetTravelPackageList_ShareRt pRt) {
            GetTravelPackageList_ShareRp _rp = new GetTravelPackageList_ShareRp();

            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetTravelPackageList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region SMS History
        public GetSMSHistory_ShareRp GetSMSHistory(GetSMSHistory_ShareRt pRt) {
            GetSMSHistory_ShareRp _rp = new GetSMSHistory_ShareRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetSMSHistory(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSMSAdditionalExpensesBookingRp GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt) {
            GetSMSAdditionalExpensesBookingRp _rp = new GetSMSAdditionalExpensesBookingRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetSMSAdditionalExpensesBooking(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSMSLangByAgentCodeInRp GetSMSLangByAgentCodeIn(GetSMSLangByAgentCodeInRt pRt) {
            GetSMSLangByAgentCodeInRp _rp = new GetSMSLangByAgentCodeInRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetSMSLangByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region SMS Template By Prefix
        public GetSMSTemplateByPrefix_ShareRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefix_ShareRt pRt) {
            GetSMSTemplateByPrefix_ShareRp _rp = new GetSMSTemplateByPrefix_ShareRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetSMSTemplateByPrefix(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Agent SMS Preference
        public GetAgentSMSPreferenceRp GetAgentSMSPreference(GetAgentSMSPreferenceRt pRt) {
            GetAgentSMSPreferenceRp _rp = new GetAgentSMSPreferenceRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetAgentSMSPreference(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSMSSendToSunPeopleRp GetSMSSendToSunPeople(GetSMSSendToSunPeopleRt pRt) {
            GetSMSSendToSunPeopleRp _rp = new GetSMSSendToSunPeopleRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetSMSSendToSunPeople(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSMSSendToSunPeopleForInventoryRp GetSMSSendToSunPeopleForInventory(GetSMSSendToSunPeopleForInventoryRt pRt) {
            var _rp = new GetSMSSendToSunPeopleForInventoryRp();
            string _msg = string.Empty;

            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetSMSSendToSunPeopleForInventory(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = (e.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string GetFollowUsrToSunPeople(GetFollowUsrToSunPeopleRt pRt) {
            var _msg = string.Empty;

            var _info = new ShareInfo();
            return _info.GetFollowUsrToSunPeople(pRt, ref _msg);
        }

        public string GetFollowUsrVIPToSunPeople(GetFollowUsrVIPToSunPeopleRt pRt) {
            var _msg = string.Empty;

            var _info = new ShareInfo();
            return _info.GetFollowUsrVIPToSunPeople(pRt, ref _msg);
        }

        public GetAgentAuthTelByCodeInRp GetAgentAuthTelByCodeIn(GetAgentAuthTelByCodeInRt pRt) {
            GetAgentAuthTelByCodeInRp _rp = new GetAgentAuthTelByCodeInRp();

            string _msg = String.Empty;

            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetAgentAuthTelByCodeIn(pRt, ref _msg).ToList();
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

        public GetEventCodeList_ShareRp GetEventCodeList(GetEventCodeList_ShareRt pRt) {
            GetEventCodeList_ShareRp _rp = new GetEventCodeList_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetEventCodeList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region UcDocument
        public GetDocumentByRefTable_ShareRp GetDocumentByRefTable(GetDocumentByRefTable_ShareRt pRt) {
            GetDocumentByRefTable_ShareRp _rp = new GetDocumentByRefTable_ShareRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.pLst = _info.GetDocumentByRefTable(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.pLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.pLst = null;
            }
            return _rp;
        }
        #endregion

        #region Complaint
        public GetCompByUser_ShareRp GetCompByUser(GetCompByUser_ShareRt pRt) {
            GetCompByUser_ShareRp _rp = new GetCompByUser_ShareRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetCompByUser(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Unqualified
        public GetUnqualifiedLstRp GetUnqualifiedLst(GetUnqualifiedLstRt pRt) {
            GetUnqualifiedLstRp _rp = new GetUnqualifiedLstRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetUnqualifiedLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUnqualifiedRp GetUnqualified(GetUnqualifiedRt pRt) {
            GetUnqualifiedRp _rp = new GetUnqualifiedRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.result = _info.GetUnqualified(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.result = null;
            }

            return _rp;
        }
        public SetUnqualifiedRp SetUnqualified(SetUnqualifiedRt pRt) {
            SetUnqualifiedRp _rp = new SetUnqualifiedRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.SetUnqualified(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Custom Query
        public GetCustomQuery_ShareRp GetCustomQuery(GetCustomQuery_ShareRt pRt) {
            GetCustomQuery_ShareRp _rp = new GetCustomQuery_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetCustomQuery(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomQueryLst_ShareRp GetCustomQueryLst(GetCustomQueryLst_ShareRt pRt) {
            GetCustomQueryLst_ShareRp _rp = new GetCustomQueryLst_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetCustomQueryLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCustomQuery_ShareRp SetCustomQuery(SetCustomQuery_ShareRt pRt) {
            SetCustomQuery_ShareRp _rp = new SetCustomQuery_ShareRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.SetCustomQuery(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomQueryColumn_ShareRp GetCustomQueryColumn(GetCustomQueryColumn_ShareRt pRt) {
            GetCustomQueryColumn_ShareRp _rp = new GetCustomQueryColumn_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetCustomQueryColumn(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomQueryColumnLst_ShareRp GetCustomQueryColumnLst(GetCustomQueryColumnLst_ShareRt pRt) {
            GetCustomQueryColumnLst_ShareRp _rp = new GetCustomQueryColumnLst_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetCustomQueryColumnLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCustomQueryColumn_ShareRp SetCustomQueryColumn(SetCustomQueryColumn_ShareRt pRt) {
            SetCustomQueryColumn_ShareRp _rp = new SetCustomQueryColumn_ShareRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.SetCustomQueryColumn(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomQueryFilter_ShareRp GetCustomQueryFilter(GetCustomQueryFilter_ShareRt pRt) {
            GetCustomQueryFilter_ShareRp _rp = new GetCustomQueryFilter_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetCustomQueryFilter(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomQueryFilterLst_ShareRp GetCustomQueryFilterLst(GetCustomQueryFilterLst_ShareRt pRt) {
            GetCustomQueryFilterLst_ShareRp _rp = new GetCustomQueryFilterLst_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetCustomQueryFilterLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCustomQueryFilter_ShareRp SetCustomQueryFilter(SetCustomQueryFilter_ShareRt pRt) {
            SetCustomQueryFilter_ShareRp _rp = new SetCustomQueryFilter_ShareRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.SetCustomQueryFilter(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomQueryLstByTargetGroup_ShareRp GetCustomQueryLstByTargetGroup(GetCustomQueryLstByTargetGroup_ShareRt pRt) {
            GetCustomQueryLstByTargetGroup_ShareRp _rp = new GetCustomQueryLstByTargetGroup_ShareRp();
            string _msg = String.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetCustomQueryLstByTargetGroup(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Booking Related Expenses Transaction
        public GetBookingRelatedExpTranLstRp GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLstRt pRt) {
            GetBookingRelatedExpTranLstRp _rp = new GetBookingRelatedExpTranLstRp();
            string _msg = string.Empty;

            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetBookingRelatedExpTranLst(pRt, ref _msg).ToList();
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
        public GetBooking_ShareRp GetBooking(GetBooking_ShareRt pRt) {
            var response = new GetBooking_ShareRp();
            string msg = string.Empty;

            try {
                var info = new ShareInfo();
                response.wLst = info.GetBooking(pRt, ref msg);
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetRoomBookingRefNoForShareRp GetRoomBookingRefNoForShare(GetRoomBookingRefNoForShareRt pRt) {
            var response = new GetRoomBookingRefNoForShareRp();
            string msg = string.Empty;

            try {
                var info = new ShareInfo();
                response.wLst = info.GetRoomBookingRefNoForShare(pRt, ref msg);
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetHotelRequestNoForShareRp GetHotelRequestNoForShare(GetHotelRequestNoForShareRt pRt) {
            GetHotelRequestNoForShareRp _rp = new GetHotelRequestNoForShareRp();
            string _msg = String.Empty;
            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetHotelRequestNoForShare(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPurchaseLotNoForShareRp GetPurchaseLotNoForShare(GetPurchaseLotNoForShareRt pRt) {
            var _rp = new GetPurchaseLotNoForShareRp();
            var _msg = string.Empty;

            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetPurchaseLotNoForShare(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = (e.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetStockSalesRefNoForShareRp GetStockSalesRefNoForShare(GetStockSalesRefNoForShareRt pRt) {
            var _rp = new GetStockSalesRefNoForShareRp();
            var _msg = string.Empty;

            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetStockSalesRefNoForShare(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = (e.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region get static AirportList
        public GetAirportListForShareRp GetAirportList(GetAirportListForShareRt pRt) {
            GetAirportListForShareRp _rp = new GetAirportListForShareRp();
            string _msg = String.Empty;
            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetAirportListForShare(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region GetTravelAgencyList
        public GetTravelAgencyList_ShareRp GetTravelAgencyList(GetTravelAgencyList_ShareRt pRt) {
            GetTravelAgencyList_ShareRp _rp = new GetTravelAgencyList_ShareRp();
            string _msg = String.Empty;
            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetTravelAgencyList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Complaint
        public GetComplaintForShareRp GetComplaintForShare(GetComplaintForShareRt pRt) {
            var response = new GetComplaintForShareRp();
            string msg = string.Empty;

            try {
                var info = new ShareInfo();
                response.wLst = info.GetComplaintForShare(pRt, ref msg);
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }
        #endregion

        #region 
        public CRM_GetUsrSMSTel_ForManageRp CRM_GetUsrSMSTel_ForManage(CRM_GetUsrSMSTel_ForManageRt pRt) {
            CRM_GetUsrSMSTel_ForManageRp _rp = new CRM_GetUsrSMSTel_ForManageRp();
            string _msg = String.Empty;
            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.CRM_GetUsrSMSTel_ForManage(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public CRM_GetUsrSMSGroupBySMSTypeRp CRM_GetUsrSMSGroupBySMSType(CRM_GetUsrSMSGroupBySMSTypeRt pRt) {
            CRM_GetUsrSMSGroupBySMSTypeRp _rp = new CRM_GetUsrSMSGroupBySMSTypeRp();
            string _msg = String.Empty;
            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.CRM_GetUsrSMSGroupBySMSType(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region GetServiceCounter
        public GetServiceCounter_ShareRp GetServiceCounterList() {
            GetServiceCounter_ShareRp _rp = new GetServiceCounter_ShareRp();
            string _msg = String.Empty;

            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetServiceCounter(ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetServiceCounterDeptTel_ShareRp GetServiceCounterDeptTel(GetServiceCounterDeptTel_ShareRt pRt) {
            GetServiceCounterDeptTel_ShareRp _rp = new GetServiceCounterDeptTel_ShareRp();
            string _msg = String.Empty;
            try {
                ShareInfo _info = new ShareInfo();
                _rp.wLst = _info.GetServiceCounterDeptTel(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region 戶口跟進人
        public GetAgentFollowLstRp GetAgentFollowLst(GetAgentFollowLstRt pRt) {
            var _rp = new GetAgentFollowLstRp();
            var _msg = String.Empty;

            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetAgentFollowLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = (e.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public CRM_GetSMSAgentFollowTelRp CRM_GetSMSAgentFollowTel(CRM_GetSMSAgentFollowTelRt pRt) {
            CRM_GetSMSAgentFollowTelRp _rp = new CRM_GetSMSAgentFollowTelRp();
            var _msg = String.Empty;

            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.CRM_GetSMSAgentFollowTel(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = (e.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Golf Course
        public GetGolfCourseListForShareRp GetGolfCourseList(GetGolfCourseListForShareRt pRt) {
            GetGolfCourseListForShareRp _rp = new GetGolfCourseListForShareRp();
            string _msg = String.Empty;
            try {
                var _info = new ShareInfo();
                _rp.wLst = _info.GetGolfCourseListForShare(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion
    }
}

