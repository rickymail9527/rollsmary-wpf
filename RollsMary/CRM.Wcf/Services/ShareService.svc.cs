using CRM.Data.Infos.Share;
using CRM.Data.RequestModels.Share;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class ShareService : IShareService {
        private TResult Invoke<TResult>(Func<ShareInfo, TResult> pMethod, ref string pMsg) {
            var _result = default(TResult);

            try {
                var _info = new ShareInfo();

                _result = pMethod.Invoke(_info);

                pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
            } catch (Exception e) {
                _result = default(TResult);

                pMsg = $"{e.Message}{pMsg}";
            }

            return _result;
        }

        #region Route
        public GetRoute_ShareRp GetRoute(GetRoute_ShareRt pRt) {
            var _rp = new GetRoute_ShareRp();
            string _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRoute(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region TicketCollectionPoint
        public GetTicketCollectionPoint_ShareRp GetTicketCollectionPoint(GetTicketCollectionPoint_ShareRt pRt) {
            var _rp = new GetTicketCollectionPoint_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTicketCollectionPoint(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Voucher
        public GetVoucher_ShareRp GetVoucher(GetVoucher_ShareRt pRt) {
            var _rp = new GetVoucher_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetVoucher(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region User
        public GetMUsr_ById_ShareRp GetMUsr_ById(GetMUsr_ById_ShareRt pRt) {
            var _rp = new GetMUsr_ById_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetMUsr_ById(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetUserByRowIdRp GetUserByRowId(GetUserByRowIdRt pRt) {
            var _rp = new GetUserByRowIdRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetUserByRowId(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetUsers_ByDept_ShareRp GetUsers_ByDept(GetUsers_ByDept_ShareRt pRt) {
            var _rp = new GetUsers_ByDept_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetUsers_ByDept(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetDeptFollowUser_ShareRp GetDeptFollowUser(GetDeptFollowUser_ShareRt pRt) {
            var _rp = new GetDeptFollowUser_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetDeptFollowUser(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Get Agent/Auth List
        public GetAgentAuthList_AgentCode_ShareRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCode_ShareRt pRt) {
            var _rp = new GetAgentAuthList_AgentCode_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentAuthList_ByAgentCode(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentAuthListDtl_ByAgentCodeIn_ShareRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeIn_ShareRt pRt) {
            var _rp = new GetAgentAuthListDtl_ByAgentCodeIn_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentAuthListDtl_ByAgentCodeIn(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentAuthList_ByCName_ShareRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCName_ShareRt pRt) {
            var _rp = new GetAgentAuthList_ByCName_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentAuthList_ByCName(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt) {
            var _rp = new GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentAuthList_ByAgentCodeInForPassenger(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Hotel
        public GetHotel_ShareRp GetHotel(GetHotel_ShareRt pRt) {
            var _rp = new GetHotel_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotel(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Task Sheet
        public SetTaskSheet_ShareRp SetTaskSheet(SetTaskSheet_ShareRt pRt, ActionType type) {
            var _rp = new SetTaskSheet_ShareRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetTaskSheet(pRt, type, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetTaskSheet_ShareRp GetTaskSheet(GetTaskSheet_ShareRt pRt) {
            var _rp = new GetTaskSheet_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTaskSheet(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetTaskSheetLst_Base_ShareRp GetTaskSheetLst_Base(GetTaskSheetLst_Base_ShareRt pRt) {
            var _rp = new GetTaskSheetLst_Base_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTaskSheetLst_Base(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetTaskSheetUsr_ShareRp SetTaskSheetUsr(SetTaskSheetUsr_ShareRt pRt, ActionType type) {
            var _rp = new GetTaskSheetUsr_ShareRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetTaskSheetUsr(pRt, type, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetTaskSheetUsrLstRp GetTaskSheetUsrLst(GetTaskSheetUsrLstRt pRt) {
            var _rp = new GetTaskSheetUsrLstRp();

            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTaskSheetUsrLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }


        public GetTaskSheetTypeLst_ShareRp GetTaskSheetTypeLst(GetTaskSheetTypeLst_ShareRt pRt) {
            var _rp = new GetTaskSheetTypeLst_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTaskSheetTypeLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Travel Package
        public GetTravelPackageList_ShareRp GetTravelPackageList(GetTravelPackageList_ShareRt pRt) {
            var _rp = new GetTravelPackageList_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTravelPackageList(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region SMS
        public GetSMSHistory_ShareRp GetSMSHistory(GetSMSHistory_ShareRt pRt) {
            var _rp = new GetSMSHistory_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetSMSHistory(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetSMSAdditionalExpensesBookingRp GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt) {
            var _rp = new GetSMSAdditionalExpensesBookingRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetSMSAdditionalExpensesBooking(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetSMSLangByAgentCodeInRp GetSMSLangByAgentCodeIn(GetSMSLangByAgentCodeInRt pRt) {
            var _rp = new GetSMSLangByAgentCodeInRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetSMSLangByAgentCodeIn(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetSMSTemplateByPrefix_ShareRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefix_ShareRt pRt) {
            var _rp = new GetSMSTemplateByPrefix_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetSMSTemplateByPrefix(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentSMSPreferenceRp GetAgentSMSPreference(GetAgentSMSPreferenceRt pRt) {
            var _rp = new GetAgentSMSPreferenceRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentSMSPreference(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetSMSSendToSunPeopleRp GetSMSSendToSunPeople(GetSMSSendToSunPeopleRt pRt) {
            var _rp = new GetSMSSendToSunPeopleRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetSMSSendToSunPeople(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetSMSSendToSunPeopleForInventoryRp GetSMSSendToSunPeopleForInventory(GetSMSSendToSunPeopleForInventoryRt pRt) {
            var _rp = new GetSMSSendToSunPeopleForInventoryRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetSMSSendToSunPeopleForInventory(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public CRM_GetUsrSMSTel_ForManageRp CRM_GetUsrSMSTel_ForManage(CRM_GetUsrSMSTel_ForManageRt pRt) {
            var _rp = new CRM_GetUsrSMSTel_ForManageRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.CRM_GetUsrSMSTel_ForManage(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }


        public CRM_GetUsrSMSGroupBySMSTypeRp CRM_GetUsrSMSGroupBySMSType(CRM_GetUsrSMSGroupBySMSTypeRt pRt) {
            var _rp = new CRM_GetUsrSMSGroupBySMSTypeRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.CRM_GetUsrSMSGroupBySMSType(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public string GetFollowUsrToSunPeople(GetFollowUsrToSunPeopleRt pRt) {
            var _msg = string.Empty;

            var _result = this.Invoke(_info => _info.GetFollowUsrToSunPeople(pRt, ref _msg), ref _msg);

            return _result;
        }

        public GetAgentAuthTelByCodeInRp GetAgentAuthTelByCodeIn(GetAgentAuthTelByCodeInRt pRt) {
            var _rp = new GetAgentAuthTelByCodeInRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentAuthTelByCodeIn(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Event Code
        public GetEventCodeLstRp GetEventCodeLst(GetEventCodeLstRt pRt) {
            var _rp = new GetEventCodeLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetEventCodeLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Document
        public SetDocument_ShareRp SetDocument(SetDocument_ShareRt pRt) {
            var _rp = new SetDocument_ShareRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetDocument(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetDocumentByRefTable_ShareRp GetDocumentByRefTable(GetDocumentByRefTable_ShareRt pRt) {
            var _rp = new GetDocumentByRefTable_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetDocumentByRefTable(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Unqualified
        public SetUnqualifiedRp SetUnqualified(SetUnqualifiedRt pRt) {
            var _rp = new SetUnqualifiedRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetUnqualified(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetUnqualifiedRp GetUnqualified(GetUnqualifiedRt pRt) {
            var _rp = new GetUnqualifiedRp();
            var _msg = string.Empty;

            _rp.wResult = this.Invoke(_info => _info.GetUnqualified(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetUnqualifiedLstRp GetUnqualifiedLst(GetUnqualifiedLstRt pRt) {
            var _rp = new GetUnqualifiedLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetUnqualifiedLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Custom Query
        public SetCustomQuery_ShareRp SetCustomQuery(SetCustomQuery_ShareRt pRt) {
            var _rp = new SetCustomQuery_ShareRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetCustomQuery(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetCustomQuery_ShareRp GetCustomQuery(GetCustomQuery_ShareRt pRt) {
            var _rp = new GetCustomQuery_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCustomQuery(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCustomQueryLst_ShareRp GetCustomQueryLst(GetCustomQueryLst_ShareRt pRt) {
            var _rp = new GetCustomQueryLst_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCustomQueryLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetCustomQueryColumn_ShareRp SetCustomQueryColumn(SetCustomQueryColumn_ShareRt pRt) {
            var _rp = new SetCustomQueryColumn_ShareRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetCustomQueryColumn(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetCustomQueryColumn_ShareRp GetCustomQueryColumn(GetCustomQueryColumn_ShareRt pRt) {
            var _rp = new GetCustomQueryColumn_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCustomQueryColumn(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCustomQueryColumnLst_ShareRp GetCustomQueryColumnLst(GetCustomQueryColumnLst_ShareRt pRt) {
            var _rp = new GetCustomQueryColumnLst_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCustomQueryColumnLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetCustomQueryFilter_ShareRp SetCustomQueryFilter(SetCustomQueryFilter_ShareRt pRt) {
            var _rp = new SetCustomQueryFilter_ShareRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetCustomQueryFilter(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetCustomQueryFilter_ShareRp GetCustomQueryFilter(GetCustomQueryFilter_ShareRt pRt) {
            var _rp = new GetCustomQueryFilter_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCustomQueryFilter(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCustomQueryFilterLst_ShareRp GetCustomQueryFilterLst(GetCustomQueryFilterLst_ShareRt pRt) {
            var _rp = new GetCustomQueryFilterLst_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCustomQueryFilterLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCustomQueryLstByTargetGroup_ShareRp GetCustomQueryLstByTargetGroup(GetCustomQueryLstByTargetGroup_ShareRt pRt) {
            var _rp = new GetCustomQueryLstByTargetGroup_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCustomQueryLstByTargetGroup(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Booking
        public GetBooking_ShareRp GetBooking(GetBooking_ShareRt pRt) {
            var _rp = new GetBooking_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBooking(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetRoomBookingRefNoForShareRp GetRoomBookingRefNoForShare(GetRoomBookingRefNoForShareRt pRt) {
            var _rp = new GetRoomBookingRefNoForShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRoomBookingRefNoForShare(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelRequestNoForShareRp GetHotelRequestNoForShare(GetHotelRequestNoForShareRt pRt) {
            var _rp = new GetHotelRequestNoForShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelRequestNoForShare(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPurchaseLotNoForShareRp GetPurchaseLotNoForShare(GetPurchaseLotNoForShareRt pRt) {
            var _rp = new GetPurchaseLotNoForShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPurchaseLotNoForShare(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockSalesRefNoForShareRp GetStockSalesRefNoForShare(GetStockSalesRefNoForShareRt pRt) {
            var _rp = new GetStockSalesRefNoForShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockSalesRefNoForShare(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingRelatedExpTranLstRp GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLstRt pRt) {
            var _rp = new GetBookingRelatedExpTranLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingRelatedExpTranLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Airport
        public GetAirportLstForShareRp GetAirportLst(GetAirportLstForShareRt pRt) {
            var _rp = new GetAirportLstForShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAirportLstForShare(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region TravelAgency
        public GetTravelAgencyList_ShareRp GetTravelAgencyList(GetTravelAgencyList_ShareRt pRt) {
            var _rp = new GetTravelAgencyList_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTravelAgencyList(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Complaint
        public GetComplaintForShareRp GetComplaintForShare(GetComplaintForShareRt pRt) {
            var _rp = new GetComplaintForShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetComplaintForShare(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region GetServiceCounter
        public GetServiceCounter_ShareRp GetServiceCounterLst() {
            var _rp = new GetServiceCounter_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetServiceCounter(ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetServiceCounterDeptTel_ShareRp GetServiceCounterDeptTel(GetServiceCounterDeptTel_ShareRt pRt) {
            var _rp = new GetServiceCounterDeptTel_ShareRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetServiceCounterDeptTel(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 戶口跟進人
        public GetAgentFollowLstRp GetAgentFollowLst(GetAgentFollowLstRt pRt) {
            var _rp = new GetAgentFollowLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentFollowLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion
    }
}

