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
        public GetRouteLstRp GetRouteLst(GetRouteLstRt pRt) {
            var _rp = new GetRouteLstRp();
            string _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRouteLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region TicketCollectionPoint
        public GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt) {
            var _rp = new GetTicketCollectionPointRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTicketCollectionPoint(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Voucher
        public GetVoucherRp GetVoucher(GetVoucherRt pRt) {
            var _rp = new GetVoucherRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetVoucher(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region User
        public GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt pRt) {
            var _rp = new GetMUsr_ByIdRp();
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

        public GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt) {
            var _rp = new GetUsers_ByDeptRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetUsers_ByDept(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetDeptFollowUserRp GetDeptFollowUser(GetDeptFollowUserRt pRt) {
            var _rp = new GetDeptFollowUserRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetDeptFollowUser(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Get Agent/Auth List
        public GetAgentAuthList_AgentCodeRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCodeRt pRt) {
            var _rp = new GetAgentAuthList_AgentCodeRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentAuthList_ByAgentCode(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentAuthListDtl_ByAgentCodeInRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeInRt pRt) {
            var _rp = new GetAgentAuthListDtl_ByAgentCodeInRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentAuthListDtl_ByAgentCodeIn(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentAuthList_ByCNameRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCNameRt pRt) {
            var _rp = new GetAgentAuthList_ByCNameRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentAuthList_ByCName(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt) {
            var _rp = new GetAgentAuthList_ByAgentCodeInForPassengerRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentAuthList_ByAgentCodeInForPassenger(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Hotel
        public GetHotelLstRp GetHotelLst(GetHotelLstRt pRt) {
            var _rp = new GetHotelLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Task Sheet
        public SetTaskSheetRp SetTaskSheet(SetTaskSheetRt pRt, ActionType type) {
            var _rp = new SetTaskSheetRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetTaskSheet(pRt, type, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetTaskSheetRp GetTaskSheet(GetTaskSheetRt pRt) {
            var _rp = new GetTaskSheetRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTaskSheet(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetTaskSheetLst_BaseRp GetTaskSheetLst_Base(GetTaskSheetLst_BaseRt pRt) {
            var _rp = new GetTaskSheetLst_BaseRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTaskSheetLst_Base(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetTaskSheetUsrRp SetTaskSheetUsr(SetTaskSheetUsrRt pRt, ActionType type) {
            var _rp = new GetTaskSheetUsrRp();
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


        public GetTaskSheetTypeLstRp GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt) {
            var _rp = new GetTaskSheetTypeLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTaskSheetTypeLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Travel Package
        public GetTravelPackageListRp GetTravelPackageList(GetTravelPackageListRt pRt) {
            var _rp = new GetTravelPackageListRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTravelPackageList(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region SMS
        public GetSMSHistoryRp GetSMSHistory(GetSMSHistoryRt pRt) {
            var _rp = new GetSMSHistoryRp();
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

        public GetSMSTemplateByPrefixRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefixRt pRt) {
            var _rp = new GetSMSTemplateByPrefixRp();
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
        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
            var _rp = new SetDocumentRp();
            int? _errCode = 0;
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.SetDocument(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetDocumentByRefTableRp GetDocumentByRefTable(GetDocumentByRefTableRt pRt) {
            var _rp = new GetDocumentByRefTableRp();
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
        public GetBookingRp GetBooking(GetBookingRt pRt) {
            var _rp = new GetBookingRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBooking(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetRoomBookingRefNoRp GetRoomBookingRefNo(GetRoomBookingRefNoRt pRt) {
            var _rp = new GetRoomBookingRefNoRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRoomBookingRefNo(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelRequestNoRp GetHotelRequestNo(GetHotelRequestNoRt pRt) {
            var _rp = new GetHotelRequestNoRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelRequestNo(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPurchaseLotNoRp GetPurchaseLotNo(GetPurchaseLotNoRt pRt) {
            var _rp = new GetPurchaseLotNoRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPurchaseLotNo(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetStockSalesRefNoRp GetStockSalesRefNo(GetStockSalesRefNoRt pRt) {
            var _rp = new GetStockSalesRefNoRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetStockSalesRefNo(pRt, ref _msg), ref _msg);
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
        public GetAirportLstRp GetAirportLst(GetAirportLstRt pRt) {
            var _rp = new GetAirportLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAirportLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region TravelAgency
        public GetTravelAgencyLstRp GetTravelAgencyLst(GetTravelAgencyLstRt pRt) {
            var _rp = new GetTravelAgencyLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTravelAgencyLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region Complaint
        public GetComplaintRp GetComplaint(GetComplaintRt pRt) {
            var _rp = new GetComplaintRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetComplaint(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region GetServiceCounter
        public GetServiceCounterRp GetServiceCounterLst() {
            var _rp = new GetServiceCounterRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetServiceCounter(ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetServiceCounterDeptTelRp GetServiceCounterDeptTel(GetServiceCounterDeptTelRt pRt) {
            var _rp = new GetServiceCounterDeptTelRp();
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

