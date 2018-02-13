using CRM.Booking.Model;
using CRM.Data.DataContext.BookingDataContext;
using CRM.Data.DataContext.ShareContext;
using CRM.Data.Helpers;
using CRM.Data.Infos.Booking;
using CRM.Data.Infos.Share;
using CRM.Data.RequestModels.Booking;
using CRM.Data.RequestModels.Share;
using CRM.Share.Global;
using CRM.Share.Global.Constants;
using NUnit.Framework;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.Infos.Base;
using RollsMary.Data.Infos.Core;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Data.RequestModels.Core;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using TechTalk.SpecFlow;

namespace CRM.DataTests.StepDefinitions {
    [Binding]
    public class ActionBookingAirTicketSteps {
        private BookingInfo __info = null;
        private CoreInfo __coreInfo = null;
        private BaseInfo __baseInfo = null;
        private ShareInfo __shareInfo = null;
        private ActionBookingAirTicketRt __actionBookingAirTicketResultData;
        private GetTicketCollectionResult __ticketCollectionResultData;
        private GetAgentByAgentCode_UserControlResult __agentData;
        List<GetVoucherResult> __getVoucherData;
        private GetTaskSheetResult __taskSheetResultData;
        private UcPassengerInfoModel __ucPassengerInfoModel;
        //private GetRoomBookingDetailsResult __getRoomBookingResult;
        private Data.DataContext.ShareContext.GetAgentAuthList_ByAgentCodeInResult __accountOwner;

        private long? __bookingRid = 0;

        ObservableCollection<Option> __ticketChangeOptionLst = null;
        ObservableCollection<Option> __paymentMethodLst = null;
        ObservableCollection<Option> __currencyLst = null;
        ObservableCollection<Option> __statusLst = null;
        ObservableCollection<Option> __refundLst = null;
        ObservableCollection<Option> __giftReasonLst = null;
        ObservableCollection<Option> __bookingFlightTypeLst = null;
        ObservableCollection<Option> __travelClassLst = null;
        ObservableCollection<Option> __travelAgencyList = null;
        ObservableCollection<Option> __airLineList = null;
        ObservableCollection<Option> __ticketCollectionPointLst = null;
        ObservableCollection<Option> __airportOptionsLst = null;
        ObservableCollection<Option> __supplierLst = null;

        ObservableCollection<Option> __taskTypeList = new ObservableCollection<Option>();
        ObservableCollection<Option> __subTaskTypeList = new ObservableCollection<Option>();
        ObservableCollection<GetPassengerDetailsByBookingId_BookingResult> __passengerInfoListData;

        List<SetPassengerTravelDocResult> __setPassengerTravelDoc;
        List<UcAirTicketRouteModel> __airRouteLst;
        List<GetPerson_BookingResult> __clientLst;
        GetPerson_BookingResult __clientData;
        List<GetAirportListForBookingResult> __airportLst = null;
        List<mServiceCounterModel> __mServiceCounter = new List<mServiceCounterModel>();
        List<Option> __departmentList = new List<Option>();
        List<Option> __unQualifiedReasonLst;

        [Given(@"setup db instance for ActionBookingAirTicket")]
        public void GivenSetupDbInstanceForActionBookingAirTicket() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");

            if (__info == null)
                __info = new BookingInfo();

            if (__coreInfo == null)
                __coreInfo = new CoreInfo();

            if (__shareInfo == null)
                __shareInfo = new ShareInfo();

            if (__baseInfo == null)
                __baseInfo = new BaseInfo();

            LoginInfo.wCompMainNo = 10;
            LoginInfo.wUsrSysLang = "zh-tw";
            LoginInfo.wUserRid = 10000000010001;
            LoginInfo.wDept = "IT";

            this.__actionBookingAirTicketResultData = new ActionBookingAirTicketRt() { bIp = LoginInfo.wCurrentIp };
            this.__actionBookingAirTicketResultData.pBookingResult = new SetBookingResult();
            this.__actionBookingAirTicketResultData.pBookingAirTicketResult = new GetBookingAirTicketResult();
            this.__actionBookingAirTicketResultData.pTicketCollectionResult = new SetTicketCollectionResult();
            this.__ticketCollectionResultData = new GetTicketCollectionResult();
        }

        [Given(@"Load DropDown Data for ActionBookingAirTicket")]
        public void GivenLoadDropDownDataForActionBookingAirTicket() {
            string _msg = "";
            //load mLookup
            var _list = __coreInfo.GetCRMDBLookUp(new GetCRMDBLookupRt() { pLang = LoginInfo.wUsrSysLang }, ref _msg);

            Assert.IsTrue(_list != null && _list.Count > 0, "GetCRMDBLookup: no data loaded");
            _list.ForEach(e => SysInfo.mCRMDBLookup.Add(e.CastWithPropertyNames<mCRMLookupModel>()));
            Assert.IsTrue(SysInfo.mCRMDBLookup.Count > 0, "SysInfo.mCRMDBLookup: no record");

            __ticketChangeOptionLst = CRM.DataTests.Helpers.Utils.GetLookupList("AIR_TICKET_CHANGE_OPTION", false);
            __paymentMethodLst = CRM.DataTests.Helpers.Utils.GetLookupList("PAYMENT_TYPE", false);
            __currencyLst = CRM.DataTests.Helpers.Utils.GetLookupList("CURRENCY", false);
            __statusLst = CRM.DataTests.Helpers.Utils.GetLookupList("AIR_TICKET_BOOKING_STATUS", false, false);
            __refundLst = CRM.DataTests.Helpers.Utils.GetLookupList("AIR_REFUND_OPTION", false);
            __giftReasonLst = CRM.DataTests.Helpers.Utils.GetLookupList(CRMConstant.GiftReason, false);
            __bookingFlightTypeLst = CRM.DataTests.Helpers.Utils.GetLookupList(CRMConstant.AirTicketType, false);
            __travelClassLst = CRM.DataTests.Helpers.Utils.GetLookupList("AIR_CLASS", false);
            __airLineList = CRM.DataTests.Helpers.Utils.GetLookupList("AIRLINES", false);
            __travelAgencyList = LoadTravelAgency();
            __airportLst = LoadAirport();
            __ticketCollectionPointLst = LoadTicketCollectionPoint();
            __airportOptionsLst = new ObservableCollection<Option>(__airportLst.Select(item => new Option { Title = item.wCode + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? item.wCName : item.wEName) + ", " + item.wCity, Key = item.RowID.ToString() }));
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode = "HKD";
            //__airLines = CRM.DataTests.Helpers.Utils.GetLookupList("AIRLINES", false);
            //__airClass = CRM.DataTests.Helpers.Utils.GetLookupList("AIR_CLASS", false);
            //GetServiceCounter
            _msg = "";
            var _list6 = __coreInfo.GetServiceCounter(ref _msg);
            Assert.IsTrue(_list6 != null && _list6.Count > 0, "GetServiceCounter: no data loaded");
            _list6.ToList().ForEach(e => __mServiceCounter.Add(e.CastWithPropertyNames<mServiceCounterModel>()));


            _msg = "";
            var _list8 = __coreInfo.GetDepartment(ref _msg);
            Assert.IsTrue(_list8 != null && _list8.Count > 0, "GetDepartment: no data loaded");
            var __lstRealDept = _list8.Where(x => (x.wUserLineGrp ?? string.Empty) == "" && x.wIsRealDept == 'Y').OrderBy(x => x.wSeqNo).Select(x => new Option() { Title = x.wCName, Key = x.wCode, KeyID = x.RowID }).ToList();
            if (_list8 != null && _list8.Count > 0) {
                __departmentList.AddRange(__lstRealDept.Select(result => new Option { Title = result.Key.Trim() + " - " + result.Title.Trim(), Key = result.Key.ToString() }));
            }

            _msg = "";
            __supplierLst = new ObservableCollection<Option>();
            var _list9 = __info.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp }, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetTravelAgencyList error: " + _msg);
            foreach (var item in _list9.Where(obj => obj.wIsAirTic == 'Y'))
                __supplierLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString(), KeyID = item.RowID });

        }

        private ObservableCollection<Option> LoadTravelAgency() {
            string _msg = "";
            var travelAgencyList = new ObservableCollection<Option>();
            var _list = __info.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp }, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "LoadTravelAgency error: " + _msg);
            foreach (var result in _list.Where(item => item.wIsAirTic == 'Y')) {
                travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }

            return travelAgencyList;
        }

        private List<GetAirportListForBookingResult> LoadAirport() {
            string _msg = "";
            var _list = __info.GetAirportListForBooking(new GetAirportListForBookingRt() { bIp = LoginInfo.wCurrentIp }, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "LoadTravelAgency error: " + _msg);
            if (_list != null && _list.Count > 0) {
                return _list.Where(item => item.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && item.wStatus != 'T').ToList();
            }

            return new List<GetAirportListForBookingResult>();
        }

        private ObservableCollection<Option> LoadTicketCollectionPoint() {
            string _msg = "";
            var ticketCollectionPointLst = new ObservableCollection<Option>();
            var lst = Common.GetTicketCollectionPointLst();
            if (lst?.Count > 0) {
                ticketCollectionPointLst.AddRange(lst.Where(item => item.wHasAirTic == 'Y').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, wDescr = item.wAddress }));
            }

            return ticketCollectionPointLst;
        }

        [Given(@"Set AgentCode '(.*)' for ActionBookingAirTicket")]
        public void GivenSetAgentCodeForActionBookingAirTicket(string agentCode) {
            string _msg = "";
            GetAgentByAgentCodeUCRt _rt = new GetAgentByAgentCodeUCRt() {
                pLineGrp = "",
                pAgentCode = agentCode,
                pAgentCodeIn = "",
                pAgentType = "",
                pCompNo = LoginInfo.wCompMainNo,
                pLocation = "macau",
                pUserRid = 0,
                pIncludeTerminate = ""
            };
            __agentData = __baseInfo.GetAgentByAgentCodeUC(_rt, ref _msg);
            Assert.IsNotNull(__agentData, "can not found agent for " + agentCode);


            _msg = "";
            var _list = __shareInfo.GetAgentAuthList_ByAgentCode(new Data.RequestModels.Share.GetAgentAuthList_AgentCode_ShareRt() { pAgentCode = __agentData.wAgentCodeIn, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp }, ref _msg);
            //Assert.IsTrue(_list != null && _list.Count > 0, "GetAgentAuthList_ByAgentCode: no data loaded");
            if (_list != null && _list.Count > 0) {
                __accountOwner = _list.FirstOrDefault(item => item.wAuthIdentity == AUTH_IDENTITY.OWNER);
            }
        }

        [Given(@"Set BookingDetailObject for ActionBookingAirTicket")]
        public void GivenSetBookingDetailObjectForActionBookingAirTicket() {
            __actionBookingAirTicketResultData.pBookingResult.wGUID = Guid.NewGuid();
            __actionBookingAirTicketResultData.pBookingResult.wBookingType = BookingType.AIRTICKET.ToString();// booking type is air ticket need to modified with enum or mLookup table

            __actionBookingAirTicketResultData.pBookingResult.wDebitCounterRid = __mServiceCounter.Select(x => x.RowID).FirstOrDefault();
            __actionBookingAirTicketResultData.pBookingResult.wReqCounterRid = __mServiceCounter.Select(x => x.RowID).FirstOrDefault();
            __actionBookingAirTicketResultData.pBookingResult.wAgentCode = __agentData.wAgentCode;

            __actionBookingAirTicketResultData.pBookingResult.wReqAgentCodeIn = __agentData.wAgentCodeIn;

            __actionBookingAirTicketResultData.pBookingResult.wDebitAgentCodeIn = __agentData.wAgentCodeIn;
            string _accountOwnerName = (!string.IsNullOrWhiteSpace(__accountOwner?.wCName)) ? __accountOwner.wCName : string.Empty;

            //确认户主，授权人
            __actionBookingAirTicketResultData.pBookingResult.wApprovalAgentCodeIn = !string.IsNullOrWhiteSpace(_accountOwnerName) ? __accountOwner?.wAgentCodeIn : String.Empty;

            __actionBookingAirTicketResultData.pBookingResult.wReqCustomerRid = 0;
            __actionBookingAirTicketResultData.pBookingResult.wDebitCustomerRid = 0;

            var dept = __departmentList.Where(x => x.Key == "IT").Select(x => x.Key).FirstOrDefault();//要求部门;
            if (String.IsNullOrWhiteSpace(dept)) {
                dept = __departmentList.Select(x => x.Key).FirstOrDefault();
            }
            __actionBookingAirTicketResultData.pBookingResult.wReqDepartment = dept;

            __actionBookingAirTicketResultData.pBookingResult.wReqUserRid = 0;

            //if (UcStrCounterAndAccountVM.IsEnable) {
            //    if ((!string.IsNullOrEmpty(UcStrCounterAndAccountVM.wStaffRequested)) && UcStrCounterAndAccountVM.StaffReqLst != null && UcStrCounterAndAccountVM.StaffReqLst.Count > 0) {
            //        string staffSelected = UcStrCounterAndAccountVM.cmbStaffReqText;
            //        GetUsers_ByDeptResult staff = UcStrCounterAndAccountVM.StaffReqLst.FirstOrDefault(obj => obj.wCName == staffSelected);
            //        if (staff != null)
            //            __actionBookingAirTicketResultData.pBookingResult.wReqUserRid = Convert.ToInt64(staff.RowID);
            //    }
            //} else {
            //    __actionBookingAirTicketResultData.pBookingResult.wReqUserRid = UcStrCounterAndAccountVM.wStaffRequested == string.Empty ? -1 : Convert.ToInt64(UcStrCounterAndAccountVM.wStaffRequested);
            //}


            __actionBookingAirTicketResultData.pBookingResult.wAsstBooker = _accountOwnerName;
            __actionBookingAirTicketResultData.pBookingResult.wAssBookerTel = __accountOwner?.wTel ?? "";

            __actionBookingAirTicketResultData.pBookingResult.wCrtDt = RollsMary.Share.Utils.Now;
            __actionBookingAirTicketResultData.pBookingResult.wCrtBy = LoginInfo.wUserRid ?? 0;
            __actionBookingAirTicketResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid ?? 0;
            __actionBookingAirTicketResultData.pBookingResult.wUpdDt = RollsMary.Share.Utils.Now;
            __actionBookingAirTicketResultData.pBookingResult.wDebitDt = RollsMary.Share.Utils.Now;
            __actionBookingAirTicketResultData.pBookingResult.wExpDt = RollsMary.Share.Utils.Now;
            __actionBookingAirTicketResultData.pBookingResult.wCancelReasonCd = string.Empty;
            __actionBookingAirTicketResultData.pBookingResult.wOtherReason = string.Empty;
            __actionBookingAirTicketResultData.pBookingResult.wTravePkgRid = -1;
            __actionBookingAirTicketResultData.pBookingResult.wEventCodeRid = 0;
            __actionBookingAirTicketResultData.pBookingResult.wUseTravelPkg = 'N';

            __actionBookingAirTicketResultData.pBookingResult.wDeptFollwedCd = string.Empty;
            __actionBookingAirTicketResultData.pBookingResult.wStaffTelephone = string.Empty;
            __actionBookingAirTicketResultData.pBookingResult.wStaffFollwedRid = -1;
            __actionBookingAirTicketResultData.pBookingResult.wAsstBookerEmail = string.Empty;
            __actionBookingAirTicketResultData.pBookingResult.wOwnerAuthTelephone = string.Empty;
            //__actionBookingAirTicketResultData.pBookingResult.wDepositAmt = UcStrCounterAndAccountVM.wDepositAmt;
            //__actionBookingAirTicketResultData.pBookingResult.wDepositDebitDt = UcStrCounterAndAccountVM.wDepositDebitDate ?? DateTime.Today;
            __actionBookingAirTicketResultData.pBookingResult.wBookingStatus = "P";//__actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;

            __actionBookingAirTicketResultData.pBookingResult.wDeptFollwedCd = dept;
            var temp = GetUsers_ByDept(dept, "ACTIVE", LoginInfo.wUsrSysLang);

            if (temp != null && temp.Count > 0) {
                __actionBookingAirTicketResultData.pBookingResult.wReqUserRid = temp.Select(x => x.RowID).Skip(new Random().Next(temp.Count) - 1).FirstOrDefault();
                __actionBookingAirTicketResultData.pBookingResult.wStaffFollwedRid = temp.Select(x => x.RowID).FirstOrDefault();
                __actionBookingAirTicketResultData.pBookingResult.wStaffTelephone = "123456";

                var usr = temp.FirstOrDefault(item => item.RowID == __actionBookingAirTicketResultData.pBookingResult.wStaffFollwedRid);
                if (usr != null) {
                    __actionBookingAirTicketResultData.pBookingResult.wAsstBooker = usr.wCName;
                    __actionBookingAirTicketResultData.pBookingResult.wAssBookerTel = usr.wPrivateTel ?? "";
                }
            }
            __actionBookingAirTicketResultData.pBookingResult.wDepositDebitDt = RollsMary.Share.Utils.Now;
            __actionBookingAirTicketResultData.pBookingResult.wDepositDebitDate = RollsMary.Share.Utils.Now.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
            __actionBookingAirTicketResultData.pBookingResult.wDepositAmt = 1000;

        }

        public List<CRM.Data.DataContext.ShareContext.GetUsers_ByDeptResult> GetUsers_ByDept(string pDeptCd, string pStatus, string pLangCd) {
            pDeptCd = string.IsNullOrWhiteSpace(pDeptCd) ? string.Empty : pDeptCd;
            string _msg = "";
            //var _shareRepository = new ShareRepository();
            var _list = __shareInfo.GetUsers_ByDept(new GetUsers_ByDept_ShareRt { pDept = pDeptCd, pStatus = pStatus, bLangCd = pLangCd, bIp = LoginInfo.wCurrentIp }, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetTravelAgencyList error: " + _msg);
            return _list;
            //return (__deptStaffLst.FirstOrDefault(item => item.Key == pDeptCd).Value ?? new List<GetUsers_ByDeptResult>()).Where(item => string.IsNullOrWhiteSpace(pStatus) || item.wStatus == pStatus).ToList();
        }

        [Given(@"Set BookingAirDatailObject for ActionBookingAirTicket")]
        public void GivenSetBookingAirDatailObjectForActionBookingAirTicket() {
            //if (UcAdditionalExpensesLstVM != null && UcAdditionalExpensesLstVM.AdditionalExpensesList != null && UcAdditionalExpensesLstVM.AdditionalExpensesList.Count > 0)
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wAdditionalExp = 0;

            __actionBookingAirTicketResultData.pBookingAirTicketResult.wTotalAmt = 0;
            var paymethod = __paymentMethodLst.Select(x => x.Key).FirstOrDefault() ?? "";
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wPaymentMethod = paymethod;
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wTotalCost = 0;

            if (__actionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund == '\0') {
                __actionBookingAirTicketResultData.pBookingAirTicketResult.wIsRefund = 'N';
            }
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wUpdBy = LoginInfo.wUserRid ?? 0;
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wUpdDt = RollsMary.Share.Utils.Now;
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wChangeTicket = __ticketChangeOptionLst.Select(x => x.Key).FirstOrDefault();
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wOrderNo = "Test00001";

            if (__actionBookingAirTicketResultData.pBookingAirTicketResult.wTravelAgencyRid < 1)
                __actionBookingAirTicketResultData.pBookingAirTicketResult.wTravelAgencyRid = -1;
            if (string.IsNullOrEmpty(__actionBookingAirTicketResultData.pBookingAirTicketResult.wOrderNo))
                __actionBookingAirTicketResultData.pBookingAirTicketResult.wOrderNo = string.Empty;
            if (string.IsNullOrEmpty(__actionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode))
                __actionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode = string.Empty;
            if (string.IsNullOrEmpty(__actionBookingAirTicketResultData.pBookingAirTicketResult.wRemark))
                __actionBookingAirTicketResultData.pBookingAirTicketResult.wRemark = string.Empty;

            __actionBookingAirTicketResultData.pBookingAirTicketResult.wReceiptNo = "Test00001";
            if (__supplierLst.Count > 0) {
                __actionBookingAirTicketResultData.pBookingAirTicketResult.wTravelAgencyRid = __supplierLst.Select(x => x.KeyID ?? 0).FirstOrDefault();
            }
        }

        [Given(@"Set TicketCollectionDetailObject")]
        public void GivenSetTicketCollectionDetailObject() {
            if (__actionBookingAirTicketResultData.pTicketCollectionResult != null) {
                __actionBookingAirTicketResultData.pTicketCollectionResult.wTicCollPoint = __ticketCollectionResultData.wTicCollPoint;
                if (!string.IsNullOrEmpty(__ticketCollectionResultData.wTicCollPoint) && __ticketCollectionResultData != null && __ticketCollectionPointLst.Count > 0) {
                    //SelectedCollPoint = TicketCollectionPointLst.Where(dl => dl.Key == __ticketCollectionResultData.wTicCollPoint).FirstOrDefault();
                    __actionBookingAirTicketResultData.pTicketCollectionResult.wTicCollPoint = __ticketCollectionPointLst.Select(x => x.Key).FirstOrDefault() ?? "";
                    //__actionBookingAirTicketResultData.pTicketCollectionResult. = __ticketCollectionPointLst.Select(x => x.Key).FirstOrDefault() ?? "";
                }
                __actionBookingAirTicketResultData.pTicketCollectionResult.wCollRemark = __ticketCollectionResultData.wCollRemark;
            }
        }

        [When(@"I press save ActionBookingAirTicket")]
        public void WhenIPressSaveActionBookingAirTicket() {
            if (__actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus == null) {
                __actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = "P";
            }
            //// 消費券
            //__actionBookingAirTicketResultData.pVoucherResult = SetVoucherLst();
            //// 其他消費
            //__actionBookingAirTicketResultData.pAdditionalExpensesResult = SetAdditionalExpensesList();
            //// 取票地點
            //if (__actionBookingAirTicketResultData.pTicketCollectionResult.wBookingRid <= 0) {
            //    __actionBookingAirTicketResultData.pTicketCollectionResult.wBookingRid = __actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid;
            //    __actionBookingAirTicketResultData.pTicketCollectionResult.wUpdBy = base.UpdateUserRid ?? 0;
            //}
            //// 客戶資料
            //__actionBookingAirTicketResultData.pPassengerDetailsResult = SetPassengerData();
            //if (new[] { "CL", "UQ" }.Contains(__actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus)) {
            //    __actionBookingAirTicketResultData.pPassengerDetailsResult?.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = "CL");
            //}
            //// 旅遊旅遊證件
            //__actionBookingAirTicketResultData.pSetPassengerTravelDocResult = __setPassengerTravelDocList?.ToArray();

            __actionBookingAirTicketResultData.pBookingAirTicketResult.wExpiryDt = RollsMary.Share.Utils.Now;
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wFlightType = __bookingFlightTypeLst.Select(x => x.Key).FirstOrDefault();
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wStatus = 'A';
            __actionBookingAirTicketResultData.pBookingResult.wCrtBy = LoginInfo.wUserRid ?? 0;
            __actionBookingAirTicketResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid ?? 0;

            // 航線
            __actionBookingAirTicketResultData.pAirTicketRoutessResult = GetAirTicketRouteLst();
            __actionBookingAirTicketResultData.bActionType = 'I';
            __actionBookingAirTicketResultData.bMainCompNo = LoginInfo.wCompMainNo;
            __actionBookingAirTicketResultData.bNonceToken = Guid.NewGuid().ToString();
            //SetDefualtValue(__actionBookingAirTicketResultData);

            if (!new string[] { "RF", "CL", "UQ" }.Contains(__actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus)) {
                __actionBookingAirTicketResultData.pBookingResult.wCancelBy = null;
                __actionBookingAirTicketResultData.pBookingResult.wOtherReason = string.Empty;
                __actionBookingAirTicketResultData.pBookingResult.wCancelReasonCd = null;
                __actionBookingAirTicketResultData.pBookingResult.wCancelDebitDt = null;
                __actionBookingAirTicketResultData.pBookingResult.wCancelDt = null;
            }

            __actionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode = __mServiceCounter.FirstOrDefault(x => x.RowID == __actionBookingAirTicketResultData.pBookingResult.wDebitCounterRid)?.wCurrCode ?? "HKD";

            __actionBookingAirTicketResultData.pBookingResult.wCancelDate = __actionBookingAirTicketResultData.pBookingResult.wCancelDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATETIME) ?? null;
            __actionBookingAirTicketResultData.pBookingResult.wDepositDebitDate = __actionBookingAirTicketResultData.pBookingResult.wDepositDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? null;
            __actionBookingAirTicketResultData.pBookingResult.wCancelDebitDate = __actionBookingAirTicketResultData.pBookingResult.wCancelDebitDt?.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? null;
            __actionBookingAirTicketResultData.pBookingResult.wDebitDate = __actionBookingAirTicketResultData.pBookingResult.wDebitDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? null;
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wExpiryDate = __actionBookingAirTicketResultData.pBookingAirTicketResult.wExpiryDt.ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE) ?? null;
            string _msg = "";
            int? _errorCode = 0;
            __info.ActionBookingAirTicket(__actionBookingAirTicketResultData, ActionType.INSERT, ref __bookingRid, ref _errorCode, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "ActionBookingAirTicket error: " + _msg);
        }

        private List<GetAirTicketRouteLstResult> GetAirTicketRouteLst() {
            // 設定航線 - 機票
            var _routeLst = new List<GetAirTicketRouteLstResult>();
            __airRouteLst = new List<UcAirTicketRouteModel>();
            //foreach (var item in UcRouteDetailsVM.AirRouteLst) {
            Random r = new Random();
            var _arrival = __airportLst[r.Next(__airportLst.Count)];
            var _depart = __airportLst[r.Next(__airportLst.Count)];
            var _result = new GetAirTicketRouteLstResult() {
                wAirline = __airLineList.Select(x => x.Key).FirstOrDefault(),
                wClassCd = __travelClassLst.Select(x => x.Key).FirstOrDefault(),
                wArrivalAirportRid = _arrival.RowID,
                wArrivalDt = RollsMary.Share.Utils.Now.AddHours(10),
                wDepartureAirportRid = _depart.RowID,
                wTakeOffDt = RollsMary.Share.Utils.Now,
                wArrivalTerminal = "UnitTest_Arrival",
                wDepartureTerminal = "UnitTest_Depart",
                wDepartFlightNo = "UN100",
                wLine = 1,
                wIsReturn = 'N',
                wStatus = 'A',
                wIsWaiting = 'N',
                wType = BookingType.AIRTICKET.ToString()
            };
            //RollsMary.Share.Utils.CopyClassProperties(item, ref _result);
            _result.RowID = 0;
            _result.wFlightType = __actionBookingAirTicketResultData.pBookingAirTicketResult.wFlightType;
            if (_result.RowID <= 0) {
                _result.wCrtBy = LoginInfo.wUserRid ?? 0;
                _result.wCrtDt = _result.wUpdDt = RollsMary.Share.Utils.Now;
            }
            _result.wUpdBy = LoginInfo.wUserRid ?? 0;
            _result.wUpdDt = RollsMary.Share.Utils.Now;
            _routeLst.Add(_result);
            //}

            //if (__passengerRouteList?.Any() == true) {
            //}
            //foreach (var item in _routeLst) {
            //    //var _result = new GetAirTicketRouteLstResult();
            //}

            return _routeLst;
        }

        [Then(@"the result of ActionBookingAirTicket should return Booking Id")]
        public void ThenTheResultOfActionBookingAirTicketShouldReturnBookingId() {
            Assert.IsTrue(__bookingRid > 0, "no return booking id");

            __actionBookingAirTicketResultData.pBookingResult.RowID = __bookingRid ?? 0;
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid = __bookingRid ?? 0;

            if (__actionBookingAirTicketResultData.pTicketCollectionResult == null) {
                __actionBookingAirTicketResultData.pTicketCollectionResult = new SetTicketCollectionResult();
            }

            __actionBookingAirTicketResultData.pTicketCollectionResult.wBookingRid = __bookingRid ?? 0;

            var _rt = new GetBookingRt() { pBookingId = __bookingRid ?? 0, bIp = LoginInfo.wCurrentIp };
            string _msg = "";
            var _booking = __info.GetBooking(_rt, ref _msg).FirstOrDefault();
            Assert.IsNotNull(_booking);

            __actionBookingAirTicketResultData.pBookingResult.wRefNo = _booking.wRefNo;
        }

        [Given(@"add voucher for ActionBookingAirTicket")]
        public void GivenAddVoucherForActionBookingAirTicket() {
            LoadVoucherDataForAdding();
            if (__getVoucherData != null) {
                if (__getVoucherData.Count >= 3) {
                    AddVoucherLstData(__getVoucherData.Take(3).ToList());
                } else if (__getVoucherData.Count >= 2) {
                    AddVoucherLstData(__getVoucherData.Take(2).ToList());
                } else if (__getVoucherData.Count >= 1) {
                    AddVoucherLstData(__getVoucherData.Take(1).ToList());
                }
            }
        }

        private void AddVoucherLstData(List<GetVoucherResult> result) {

            //VoucherDetails _rt;
            List<SeteVoucherResult> _list = new List<SeteVoucherResult>();
            SeteVoucherResult _rt = null;
            if (result != null && result.Count > 0) {
                foreach (var item in result) {
                    _rt = new SeteVoucherResult();
                    _rt.wVoucherRid = item.RowID;
                    _rt.wVoucherNo = item.wVoucherRefNo.ToString();
                    _rt.wBookingRid = __bookingRid ?? 0;
                    _rt.wVoucherType = item.wVoucherType;
                    _rt.wAmount = item.wVoucherValue;
                    _rt.wServiceCounterName = item.wCounterCName;
                    _rt.wServiceCounterRid = item.wCounterRID;
                    _rt.wLineGrp = item.wCorporateCName;
                    _rt.wCurrCode = item.wVoucherCurrCode;
                    _rt.wRemark = item.wRemark;
                    _rt.wTicketType = "AIRTICKET";
                    _rt.wSeqNo = 1;
                    _rt.wStatus = "I";
                    _rt.wCrtDt = DateTime.Now;
                    _rt.wCrtBy = LoginInfo.wUserRid ?? 0;
                    _rt.wLineGrp = item.wCorporateCName ?? string.Empty;
                    //_rt.wUpdBy = (long)LoginInfo.wUserRid;
                    //_rt.wUpdBy = (long)base.UpdateUserRid;
                    _rt.wUpdBy = LoginInfo.wUserRid ?? 0;
                    _rt.wUpdDt = DateTime.Now;

                    if (_rt.wLineGrp == null)
                        _rt.wLineGrp = string.Empty;

                    //var q = VoucherLstData.ToList().IndexOf(VoucherLstData.Where(obj => obj.wVoucherRid == item.RowID).FirstOrDefault());
                    //if (!(q > -1)) {
                    //    VoucherLstData.Add(_rt);
                    //}
                    _list.Add(_rt);

                }
                __actionBookingAirTicketResultData.pVoucherResult = _list;
            }
        }

        private void LoadVoucherDataForAdding() {
            string _msg = "";
            __getVoucherData = __shareInfo.GetVoucher(new Data.RequestModels.Share.GetVoucher_ShareRt {
                pCounterRID = 0,
                pCorpordateRID = 0,
                pVoucherRefNo = 0,//Convert.ToInt64(string.IsNullOrEmpty(__spvm.wText1) ? "0" : __spvm.wText1),
                pVoucherType = string.Empty,
                pStatus = 'N',
                bPageSize = 20,
                bPageNum = 1,
                bLangCd = LoginInfo.wUsrSysLang,
                pFromVoucherRefNo = 0,
                pToVoucherRefNo = 0,
                bIp = LoginInfo.wCurrentIp
            }, ref _msg);

            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetVoucher error: " + _msg);

        }

        [Given(@"add task sheet for ActionBookingAirTicket")]
        public void GivenAddTaskSheetForActionBookingAirTicket() {
            __taskSheetResultData = new GetTaskSheetResult();
            __taskSheetResultData.wCompNo = LoginInfo.wCompMainNo;
            __taskSheetResultData.wDeptCd = LoginInfo.wDept;
            __taskSheetResultData.wUsrRid = (long)LoginInfo.wUserRid;
            __taskSheetResultData.wDate = DateTime.UtcNow.AddHours(8);
            __taskSheetResultData.wStatus = 'A';
            __taskSheetResultData.wTaskSheetStatus = "P";
            __taskSheetResultData.wRelatedRid = __bookingRid ?? 0;
            __taskSheetResultData.wRelatedType = "eBooking";

            __taskSheetResultData.wCounterRid = __mServiceCounter.Select(x => x.RowID).FirstOrDefault();
            __taskSheetResultData.wCompNo = __mServiceCounter.Where(q => q.RowID == __mServiceCounter.Select(x => x.RowID).FirstOrDefault()).Select(q => q.wRollexCompNo).FirstOrDefault();

            if (string.IsNullOrWhiteSpace(__taskSheetResultData.wRelateAgentCodeIn)) {
                __taskSheetResultData.wRelateAgentCodeIn = "";
            }
            if (string.IsNullOrWhiteSpace(__taskSheetResultData.wRelatedType)) {
                __taskSheetResultData.wRelatedType = "";
            }
            if (__taskSheetResultData.wRelatedRid == null) {
                __taskSheetResultData.wRelatedRid = 0;
            }
            if (string.IsNullOrWhiteSpace(__taskSheetResultData.wTaskType)) {
                __taskSheetResultData.wTaskType = "";
            }
            if (string.IsNullOrWhiteSpace(__taskSheetResultData.wSubTaskType)) {
                __taskSheetResultData.wSubTaskType = "";
            }
            if (__taskSheetResultData.wIsInhouse == default(char)) {
                __taskSheetResultData.wIsInhouse = 'N';
            }
            if (__taskSheetResultData.wHasDoc == default(char)) {
                __taskSheetResultData.wHasDoc = 'N';
            }
            if (string.IsNullOrWhiteSpace(__taskSheetResultData.wContent)) {
                __taskSheetResultData.wContent = "";
            }
            if (string.IsNullOrWhiteSpace(__taskSheetResultData.wRemark)) {
                __taskSheetResultData.wRemark = "";
            }


            __taskSheetResultData.wUpdBy = LoginInfo.wUserRid ?? 0;
            __taskSheetResultData.wUpdDt = RollsMary.Share.Utils.Now;
            __taskSheetResultData.wCrtBy = LoginInfo.wUserRid ?? 0;
            __taskSheetResultData.wFollowUpBy = LoginInfo.wUserRid ?? 0;
            __taskSheetResultData.wFollowUpDt = DateTime.UtcNow.AddHours(8);
            __taskSheetResultData.wRelateAgentCodeIn = __agentData.wAgentCodeIn;

            LoadTaskType();
            if (__taskTypeList.Count > 0) {
                __taskSheetResultData.wTaskType = __taskTypeList.Select(x => x.Key).First();
            }

            LoadSubTaskType(__taskSheetResultData.wTaskType);
            if (__subTaskTypeList.Count > 0) {
                __taskSheetResultData.wSubTaskType = __subTaskTypeList.Select(x => x.Key).First();
            }
            __taskSheetResultData.wContent = "UnitTest";
            __taskSheetResultData.wRemark = "UnitTest";

            SetTaskSheet_ShareRt _rt = new SetTaskSheet_ShareRt();
            _rt.bIp = LoginInfo.wCurrentIp;
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            //List<GetTaskSheetResult> lst = ParamIn.bData as List<GetTaskSheetResult>;
            List<GetTaskSheetResult> _lst = new List<GetTaskSheetResult>();
            _lst.Add(__taskSheetResultData);
            _rt.pData = _lst;
            string _msg = "";
            int? _errorCode = 0;
            var _list = __shareInfo.SetTaskSheet(_rt, ActionType.INSERT, ref _errorCode, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "SetTaskSheet error: " + _msg);
        }

        private void LoadTaskType() {
            GetTaskSheetTypeLst_ShareRt _rt = new GetTaskSheetTypeLst_ShareRt() {
                pDepartmentCode = __taskSheetResultData.wDeptCd,
                pParentCode = "",
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };

            string _msg = "";
            var _list = __shareInfo.GetTaskSheetTypeLst(_rt, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetTaskSheetTypeLst error: " + _msg);
            foreach (GetTaskSheetTypeLst_ShareResult result in _list) {
                __taskTypeList.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
            }
        }

        private void LoadSubTaskType(string parentCode) {
            GetTaskSheetTypeLst_ShareRt _rt = new GetTaskSheetTypeLst_ShareRt() {
                pDepartmentCode = __taskSheetResultData.wDeptCd,
                pParentCode = parentCode,
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };
            string _msg = "";
            var _list = __shareInfo.GetTaskSheetTypeLst(_rt, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetTaskSheetTypeLst for sub error: " + _msg);
            foreach (GetTaskSheetTypeLst_ShareResult result in _list) {
                __subTaskTypeList.Add(new Option { Title = result.wCode + " - " + result.wTitle, Key = result.wCode });
            }
        }

        [Given(@"add passengers for ActionBookingAirTicket")]
        public void GivenAddPassengersForActionBookingAirTicket() {

            __clientLst = LoadPerson(__agentData.wAgentCodeIn);
            __ucPassengerInfoModel = new UcPassengerInfoModel();
            __ucPassengerInfoModel.ReqAgentCode = __agentData.wAgentCode;
            __ucPassengerInfoModel.UcAirTicketRouteModelList = new List<UcAirTicketRouteModel>();
            __ucPassengerInfoModel.BookingType = BookingType.AIRTICKET;
            __ucPassengerInfoModel.BookingFlightTypeName = __bookingFlightTypeLst.FirstOrDefault(x => x.Key == __actionBookingAirTicketResultData.pBookingAirTicketResult.wFlightType)?.Title;
            //__ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(UcStrCounterAndAccountVM.wAccountRequested);
            __ucPassengerInfoModel.Currency = __currencyLst.FirstOrDefault(x => x.Key == __actionBookingAirTicketResultData.pBookingAirTicketResult.wCurrCode)?.Title;

            __ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(__agentData.wAgentCodeIn);
            __ucPassengerInfoModel.GetPassengerDetailsResult = new CRM.Booking.BookingService.GetPassengerDetailsByBookingId_BookingResult() { wCrtDt = RollsMary.Share.Utils.Now, wStatus = "A", wCrtBy = LoginInfo.wUserRid ?? 0 };
            __ucPassengerInfoModel.BookingClientStatus = string.Empty;
            __ucPassengerInfoModel.GetPassengerDetailsResult.RowID = 0;

            __ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = 1;
            __ucPassengerInfoModel.BookingRefNo = string.Format("{0}-{1}", __actionBookingAirTicketResultData.pBookingResult.wRefNo, __ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo.ToString().PadLeft(3, '0'));


            __ucPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo = "UNP00001";
            __ucPassengerInfoModel.GetPassengerDetailsResult.wAmount = 1000;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wCost = 800;

            //__ucPassengerInfoModel.UcAirTicketRouteModelList.AddRange();
            //__ucPassengerInfoModel.wDebitDt = UCDebitDateVM.wDebitDate;
            //__ucPassengerInfoModel.wExpDt = __actionBookingAirTicketResultData.pBookingResult.wExpenseDateTime;
            __ucPassengerInfoModel.BookingRid = __actionBookingAirTicketResultData.pBookingResult.RowID;
            __ucPassengerInfoModel.BookingStatus = __actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus;
            //__ucPassengerInfoModel.BookingClientStatus

            __ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy = LoginInfo.wUserRid ?? 0;

            __clientData = __clientLst[new Random().Next(__clientLst.Count)];//
            //__ucPassengerInfoModel.GetPassengerDetailsResult.wRefNo = PassengerInfoModel.GetPassengerDetailsResult.wRefNo == null ? string.Empty : PassengerInfoModel.GetPassengerDetailsResult.wRefNo;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wIsWaiting = 'N';
            __ucPassengerInfoModel.GetPassengerDetailsResult.wUpdDt = RollsMary.Share.Utils.Now;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wUpdBy = (long)LoginInfo.wUserRid;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wCName = __clientData.wCName;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wEName = __clientData.wEName;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wBirthdate = __clientData.wBirthdate;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wNickname = __clientData.wNickname;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRole = __clientData.wRoleName;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wGender = __clientData.wGender;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wExpiryDt = RollsMary.Share.Utils.Now.AddYears(3);
            // Keep original action for air ticket / heli identification
            __ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerBookingStatus = "P";
            __ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid = (long)__clientData.RowID;

            if (__agentData != null) {
                __ucPassengerInfoModel.GetPassengerDetailsResult.wAgentCode_Display = __agentData.wAgentCode_Display;
                __ucPassengerInfoModel.GetPassengerDetailsResult.wRequesterAcc = Convert.ToInt64(__agentData.wAgentCodeIn);
            }

            __ucPassengerInfoModel.GetPassengerDetailsResult.wType = PASSENGER_TYPE.AIRTICKET;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount = 0;

            //__ucPassengerInfoModel.SetPassengerTravelDocResult = SetPassengerTravelDocData();
            //__ucPassengerInfoModel.GetPassengerDetailsResult.wPersonTravelDocTypeName = _personTravelDocTypes;
            //__ucPassengerInfoModel.GetPassengerDetailsResult.wPersonTravelDocNo = _personTravelDocIDNumbers;

            List<CRM.Booking.BookingService.GetAirTicketRouteLstResult> _tmpRouteLst = new List<CRM.Booking.BookingService.GetAirTicketRouteLstResult>();
            foreach (var _routeItem in __actionBookingAirTicketResultData.pAirTicketRoutessResult) {
                var _rec = new CRM.Booking.BookingService.GetAirTicketRouteLstResult();
                RollsMary.Share.Utils.CopyClassProperties(_routeItem, ref _rec);
                _rec.RowID = _routeItem.RowID;
                _rec.wUpdDt = RollsMary.Share.Utils.Now;
                _tmpRouteLst.Add(_rec);
            }

            __ucPassengerInfoModel.AirTicketRoutesResultList = _tmpRouteLst;

            __ucPassengerInfoModel.BookingClientStatus = "P";
            __setPassengerTravelDoc = AddPersonDoc();


            __ucPassengerInfoModel.GetPassengerDetailsResult.wBookingRid = __actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingRid;
            __ucPassengerInfoModel.GetPassengerDetailsResult.wRefNo = __actionBookingAirTicketResultData.pBookingResult.wRefNo;



            __actionBookingAirTicketResultData.pBookingAirTicketResult.wTotalAmt = __ucPassengerInfoModel.GetPassengerDetailsResult.wAmount ?? 0;
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wTotalCost = __ucPassengerInfoModel.GetPassengerDetailsResult.wCost;
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wQuantity = 1;

            //ActionPassengerRt _actionPassengerResult = new ActionPassengerRt();
            //_actionPassengerResult.pPassengerDetailsResult = new SetPassengerDetailsResult {
            //    RowID = __ucPassengerInfoModel.GetPassengerDetailsResult.RowID,
            //    wBookingRid = __bookingRid ?? 0,
            //    wCheckInServiceBookingRid = __ucPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceBookingRid,
            //    wAirTicketGroupBookingRid = __ucPassengerInfoModel.GetPassengerDetailsResult.wAirTicketGroupBookingRid,
            //    wAirTicketBookingRid = __ucPassengerInfoModel.GetPassengerDetailsResult.wAirTicketBookingRid,
            //    wClientTicketNo = string.IsNullOrEmpty(__ucPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo) ? string.Empty : __ucPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo,
            //    wAirlineId = string.IsNullOrEmpty(__ucPassengerInfoModel.GetPassengerDetailsResult.wAirlineId) ? string.Empty : __ucPassengerInfoModel.GetPassengerDetailsResult.wAirlineId,
            //    wDepartFlightNo = string.IsNullOrEmpty(__ucPassengerInfoModel.GetPassengerDetailsResult.wDepartFlightNo) ? string.Empty : __ucPassengerInfoModel.GetPassengerDetailsResult.wDepartFlightNo,
            //    wTakeOffDt = __ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt,
            //    wDestination = string.IsNullOrEmpty(__ucPassengerInfoModel.GetPassengerDetailsResult.wDestination) ? string.Empty : __ucPassengerInfoModel.GetPassengerDetailsResult.wDestination,
            //    wPrivatePlaneBookingId = __ucPassengerInfoModel.GetPassengerDetailsResult.wPrivatePlaneBookingId,
            //    wClientBookingId = __ucPassengerInfoModel.GetPassengerDetailsResult.wClientBookingId,
            //    wRequesterAcc = __ucPassengerInfoModel.GetPassengerDetailsResult.wRequesterAcc,
            //    wPersonRid = __ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid,
            //    wPersonTravelDocRid = __ucPassengerInfoModel.GetPassengerDetailsResult.wPersonTravelDocRid,
            //    wRemark = string.IsNullOrEmpty(__ucPassengerInfoModel.GetPassengerDetailsResult.wRemark) ? string.Empty : __ucPassengerInfoModel.GetPassengerDetailsResult.wRemark,
            //    wStatus = __ucPassengerInfoModel.GetPassengerDetailsResult.wStatus,
            //    wPassengerBookingStatus = "P",
            //    wCrtBy = __ucPassengerInfoModel.GetPassengerDetailsResult.wCrtBy,
            //    wCrtDt = __ucPassengerInfoModel.GetPassengerDetailsResult.wCrtDt,
            //    wUpdDt = __ucPassengerInfoModel.GetPassengerDetailsResult.wUpdDt,
            //    wUpdBy = __ucPassengerInfoModel.GetPassengerDetailsResult.wUpdBy,
            //    wType = __ucPassengerInfoModel.GetPassengerDetailsResult.wType,
            //    wApplicationStatus = string.IsNullOrEmpty(__ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus) ? string.Empty : __ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationStatus,
            //    wApplicationType = string.IsNullOrEmpty(__ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationType) ? string.Empty : __ucPassengerInfoModel.GetPassengerDetailsResult.wApplicationType,
            //    wAmount = __ucPassengerInfoModel.GetPassengerDetailsResult.wAmount.HasValue ? __ucPassengerInfoModel.GetPassengerDetailsResult.wAmount : 0,
            //    wCost = __ucPassengerInfoModel.GetPassengerDetailsResult.wCost,
            //    wIsValidDateLessThanSixMnth = 'N',
            //    wRefRid = __ucPassengerInfoModel.GetPassengerDetailsResult.wRefRid,
            //    wPassengerSeqNo = __ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo,
            //    wRoomBookingRid = -1,
            //    wCasinoCardRid = __ucPassengerInfoModel.GetPassengerDetailsResult.wCasinoCardRid < 1 ? -1 : __ucPassengerInfoModel.GetPassengerDetailsResult.wCasinoCardRid,
            //    wCancelDebitDt = __ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt,
            //    wCancelDt = __ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt,
            //    wOtherReason = __ucPassengerInfoModel.GetPassengerDetailsResult.wOtherReason == null ? string.Empty : __ucPassengerInfoModel.GetPassengerDetailsResult.wOtherReason,
            //    wCancelReasonCd = __ucPassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd,
            //    wCancelBy = __ucPassengerInfoModel.GetPassengerDetailsResult.wCancelBy,
            //    wIsWaiting = __ucPassengerInfoModel.GetPassengerDetailsResult.wIsWaiting,
            //    wRouteRid = -1,
            //    wChangeOrderCount = __ucPassengerInfoModel.GetPassengerDetailsResult.wChangeOrderCount,
            //    wOrderNo = string.IsNullOrWhiteSpace(__ucPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceOrderNo) ? string.Empty : __ucPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceOrderNo,
            //    wExpiryDt = __ucPassengerInfoModel.GetPassengerDetailsResult.wExpiryDt
            //};

            ////_actionPassengerResult.pAirTicketRoutesResult = _tmpRouteLst;


            //ActionPassengerDetailsRt _rt = new ActionPassengerDetailsRt() { bIp = LoginInfo.wCurrentIp };
            //_rt.pResult = _actionPassengerResult;

            ////if (PassengerInfoModel.AdditionalExpenseModelList != null && PassengerInfoModel.AdditionalExpenseModelList.Count > 0)
            ////    _rt.pResult.pAdditionalExpenseResult = SetAdditionalExpensesList();

            //_rt.pBookingType = BookingType.AIRTICKET.ToString();
            //_actionPassengerResult.bActionType = 'I';
            //_actionPassengerResult.bMainCompNo = LoginInfo.wCompMainNo;

            //int? _errorCode = 0;
            //string _msg = "";
            //__info.ActionPassengerDetails(_rt, ActionType.INSERT, __bookingRid, ref _errorCode, ref _msg);
            //Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "ActionPassengerDetails error: " + _msg);
        }

        private List<SetPassengerTravelDocResult> AddPersonDoc() {


            int? _errorCode = 0;
            string _msg = "";


            GetPersonTravelDocListRt _rt = new GetPersonTravelDocListRt() {
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                pPersonRid = __clientData.RowID,
                pPassengerRid = -1,
                bIp = LoginInfo.wCurrentIp
            };
            _msg = "";
            var _list = __info.GetPersonTravelDocList(_rt, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetPersonTravelDocList error: " + _msg);

            var travelDoc = _list.FirstOrDefault();
            if (travelDoc == null) {
                _msg = "";
                GetPersonTravelDocListResult result = new GetPersonTravelDocListResult();
                result.wCName = __clientData.wCName;
                result.wEName = __clientData.wEName;
                result.wPersonRID = __clientData.RowID;
                result.wAgentCodeIn = __clientData.wAgentCodeIn;
                result.wStatus = (char)Status.Active;
                result.wIssueAt = "002";
                result.wIDType = "P";
                result.wIDNo = "UN98765";
                result.wExpiryDate = RollsMary.Share.Utils.Now.AddYears(5);
                result.wRemark = "UnitTest";
                result.wEnglishPinyin = "UnitTest";

                List<SetPersonTravelDocResult> list = new List<SetPersonTravelDocResult>();
                list.Add(
                     new SetPersonTravelDocResult {
                         RowID = result.RowID,
                         wPersonRID = result.wPersonRID,
                         wIDType = result.wIDType,
                         wIDNo = result.wIDNo,
                         wRefRID = result.wRefRID,
                         wIssueAt = result.wIssueAt,
                         wEnglishPinyin = string.IsNullOrEmpty(result.wEnglishPinyin) ? string.Empty : result.wEnglishPinyin,
                         wExpiryDate = result.wExpiryDate,
                         wRemark = result.wRemark,
                         wStatus = result.wStatus,
                         //wUpdBy = (long)LoginInfo.wUserRid,
                         wUpdBy = LoginInfo.wUserRid ?? 0,
                         wUpdDt = RollsMary.Share.Utils.Now,
                     });

                SetPersonTravelDocRt rt = new SetPersonTravelDocRt();
                rt.pLst = list;
                rt.bActionType = 'I';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rt.bIp = LoginInfo.wCurrentIp;

                var _return = __info.SetPersonTravelDoc(rt, ActionType.INSERT, ref _errorCode, ref _msg);
                Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "SetPersonTravelDoc error: " + _msg);

                _rt = new GetPersonTravelDocListRt() {
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    pPersonRid = __clientData.RowID,
                    pPassengerRid = -1,
                    bIp = LoginInfo.wCurrentIp
                };
                _msg = "";
                _list = __info.GetPersonTravelDocList(_rt, ref _msg);
                Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetPersonTravelDocList error: " + _msg);

                travelDoc = _list.FirstOrDefault();
            }

            List<SetPassengerTravelDocResult> _setPassengerTravelDocList = new List<SetPassengerTravelDocResult>();
            SetPassengerTravelDocResult _setPassengerTravelDocResult = new SetPassengerTravelDocResult();
            _setPassengerTravelDocResult.RowID = 0;
            _setPassengerTravelDocResult.wPassengerDetailsRid = 1;
            _setPassengerTravelDocResult.wPersonTravelDocRid = travelDoc.RowID;
            _setPassengerTravelDocResult.wUpdBy = LoginInfo.wUserRid.ToString();
            _setPassengerTravelDocResult.wUpdDt = RollsMary.Share.Utils.Now;
            _setPassengerTravelDocResult.wSeqNo = 1;
            _setPassengerTravelDocList.Add(_setPassengerTravelDocResult);

            return _setPassengerTravelDocList;
        }

        private List<GetPerson_BookingResult> LoadPerson(string wAgentCodeIn) {
            var _rt = new GetPersonRt {
                pwAgentCodeIn = wAgentCodeIn,
                pwCName = null,
                pwRole = null,
                pwStatus = 'A',
                pwLangCd = LoginInfo.wUsrSysLang,
                pwIsCompanyAgentCode = false,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            string _msg = "";
            var _list = __info.GetPerson(_rt, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "LoadPerson error: " + _msg);

            return _list;
        }

        private List<SetPassengerDetailsResult> SetPassengerData(UcPassengerInfoModel pPassengerInfoModelData) {
            List<SetPassengerDetailsResult> _passengerDetailsList = new List<SetPassengerDetailsResult>();
            List<GetPassengerDetailsByBookingId_BookingResult> _list = new List<GetPassengerDetailsByBookingId_BookingResult>();
            var _result = new GetPassengerDetailsByBookingId_BookingResult();
            RollsMary.Share.Utils.CopyClassProperties(pPassengerInfoModelData.GetPassengerDetailsResult, ref _result);
            _list.Add(_result);
            foreach (var result in _list) {
                SetPassengerDetailsResult _passengerDetailsResult = new SetPassengerDetailsResult();
                _passengerDetailsResult.wBookingRid = result.wBookingRid;
                _passengerDetailsResult.wRoomBookingRid = -1;
                _passengerDetailsResult.wCasinoCardRid = -1;
                _passengerDetailsResult.RowID = result.RowID;
                _passengerDetailsResult.wPersonRid = result.wPersonRid;
                _passengerDetailsResult.wPersonTravelDocRid = -1;
                _passengerDetailsResult.wTakeOffDt = DateTime.MinValue;
                _passengerDetailsResult.wClientTicketNo = result.wClientTicketNo;
                _passengerDetailsResult.wStatus = string.IsNullOrEmpty(result.wStatus) ? "A" : result.wStatus;

                //Note : Revert back to orginal status
                if (result.wPassengerBookingStatus == "CO" || result.wPassengerBookingStatus == "WT")
                    _passengerDetailsResult.wPassengerBookingStatus = "C";
                else
                    _passengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                _passengerDetailsResult.wAirTicketBookingRid = __actionBookingAirTicketResultData.pBookingAirTicketResult.RowID;
                _passengerDetailsResult.wAirTicketGroupBookingRid = -1;
                _passengerDetailsResult.wDestination = string.Empty;
                _passengerDetailsResult.wRemark = (string.IsNullOrEmpty(result.wRemark) ? string.Empty : result.wRemark);
                _passengerDetailsResult.wCheckInServiceBookingRid = -1;
                _passengerDetailsResult.wDepartFlightNo = string.Empty;
                _passengerDetailsResult.wAirlineId = string.Empty;
                _passengerDetailsResult.wPrivatePlaneBookingId = -1;
                _passengerDetailsResult.wRequesterAcc = result.wRequesterAcc > 0 ? result.wRequesterAcc : -1;
                _passengerDetailsResult.wClientBookingId = -1;
                _passengerDetailsResult.wUpdBy = LoginInfo.wUserRid ?? 0;
                _passengerDetailsResult.wUpdDt = RollsMary.Share.Utils.Now;
                _passengerDetailsResult.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault(-1);
                _passengerDetailsResult.wCrtDt = RollsMary.Share.Utils.Now;
                _passengerDetailsResult.wType = BookingType.AIRTICKET.ToString();
                _passengerDetailsResult.wAmount = result.wAmount;
                _passengerDetailsResult.wCost = result.wCost;
                _passengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth == '\0' ? 'N' : 'Y';
                _passengerDetailsResult.wRefRid = result.wRefRid;
                _passengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                _passengerDetailsResult.wCancelBy = result.wCancelBy;
                _passengerDetailsResult.wCancelDebitDt = result.wCancelDebitDt;
                _passengerDetailsResult.wCancelDt = result.wCancelDt;
                _passengerDetailsResult.wChangeOrderCount = result.wChangeOrderCount;
                _passengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                _passengerDetailsResult.wOtherReason = result.wOtherReason == null ? string.Empty : result.wOtherReason;
                _passengerDetailsResult.wIsWaiting = result.wIsWaiting;
                _passengerDetailsResult.wRouteRid = -1;
                _passengerDetailsResult.wExpiryDt = result.wExpiryDt;
                _passengerDetailsResult.wOrderNo = string.Empty;
                _passengerDetailsList.Add(_passengerDetailsResult);
            }
            return _passengerDetailsList;
        }

        [Then(@"I press save ActionBookingAirTicket again")]
        public void ThenIPressSaveActionBookingAirTicketAgain() {

            __actionBookingAirTicketResultData.pPassengerDetailsResult = SetPassengerData(__ucPassengerInfoModel);
            __actionBookingAirTicketResultData.pSetPassengerTravelDocResult = __setPassengerTravelDoc;

            string _msg = "";
            int? _errorCode = 0;
            __actionBookingAirTicketResultData.bActionType = 'U';
            __info.ActionBookingAirTicket(__actionBookingAirTicketResultData, ActionType.UPDATE, ref __bookingRid, ref _errorCode, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "ActionBookingAirTicket error: " + _msg);
        }

        [When(@"I cancel the booking of ActionBookingAirTicket")]
        public void WhenICancelTheBookingOfActionBookingAirTicket() {
            __unQualifiedReasonLst = new List<Option>();
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                __unQualifiedReasonLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "CANCEL_REASON").Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }));
            }
            Assert.IsTrue(__unQualifiedReasonLst?.Count > 0);
            __actionBookingAirTicketResultData.pBookingResult.wCancelBy = (long)LoginInfo.wUserRid;
            __actionBookingAirTicketResultData.pBookingResult.wCancelDt = RollsMary.Share.Utils.Now;
            __actionBookingAirTicketResultData.pBookingResult.wCancelReasonCd = __unQualifiedReasonLst.Select(x => x.Key).FirstOrDefault();
            __actionBookingAirTicketResultData.pBookingResult.wOtherReason = string.Empty;
            __actionBookingAirTicketResultData.pBookingResult.wBookingStatus = "CL";
            __actionBookingAirTicketResultData.pBookingResult.wDepositAmt = 0;
            __actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus = "CL";
        }

        [Then(@"I press save ActionBookingAirTicket for canceling")]
        public void ThenIPressSaveActionBookingAirTicketForCanceling() {
            if (new[] { "CL", "UQ" }.Contains(__actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus)) {
                __actionBookingAirTicketResultData.pPassengerDetailsResult?.Where(item => item.wStatus == "A").Foreach(item => item.wPassengerBookingStatus = "CL");
            }

            //设置小单取消/退款原因
            if (__actionBookingAirTicketResultData.pPassengerDetailsResult?.Any() == true) {
                foreach (var item in __actionBookingAirTicketResultData.pPassengerDetailsResult) {
                    var passenger = __ucPassengerInfoModel.GetPassengerDetailsResult;
                    if (passenger != null && (passenger.wPassengerBookingStatus == "CL" || passenger.wPassengerBookingStatus == "RF")) {
                        //如果小单没有取消/退款原因，使用大单取消/退款原因
                        if (string.IsNullOrWhiteSpace(passenger.wCancelReasonCd) || passenger.wCancelDt == null) {
                            item.wCancelDt = RollsMary.Share.Utils.Now;
                            item.wCancelReasonCd = __unQualifiedReasonLst.Select(x => x.Key).FirstOrDefault();
                            item.wOtherReason = string.Empty;
                            if (passenger.wPassengerBookingStatus == "RF") {
                                item.wCancelDebitDt = RollsMary.Share.Utils.Now;
                            }
                        } else {
                            //取消/退款日期
                            item.wCancelDt = passenger.wCancelDt;
                            //取消/退款日期
                            item.wCancelDebitDt = passenger.wCancelDebitDt;
                            //取消/退款原因类型
                            //原因不能为null，当null时，使用string.Empty
                            item.wCancelReasonCd = passenger.wCancelReasonCd ?? string.Empty;
                            //取消/退款其他原因
                            //原因不能为null，当null时，使用string.Empty
                            item.wOtherReason = passenger.wOtherReason ?? string.Empty;
                        }
                    }
                }
            }

            //根据大单改变小单的状态，否则会出现大、小单状态不一致的情况
            //e.g. 新建一张单，保存完成后（此时没有客户）， 完成 --> 不保存 --> 添加客户 --> 保存（大单完成，小单处理中）
            if (__actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus != "P" && __actionBookingAirTicketResultData.pPassengerDetailsResult?.Count > 0) {
                foreach (var item in __actionBookingAirTicketResultData.pPassengerDetailsResult.Where(item => item.wStatus == "A")) {
                    switch (__actionBookingAirTicketResultData.pBookingAirTicketResult.wBookingStatus) {
                        case "CL":
                        case "UQ":
                            item.wPassengerBookingStatus = "CL";
                            break;
                        case "C": // C狀態，只改變P的情況，其他狀態不變
                            if (item.wPassengerBookingStatus == "P")
                                item.wPassengerBookingStatus = "C";
                            break;
                        case "RF":// RF狀態，只改變P的情況，其他狀態不變
                            if (item.wPassengerBookingStatus == "P")
                                item.wPassengerBookingStatus = "RF";
                            break;
                        default:
                            break;
                    }

                }
            }


            string _msg = "";
            int? _errorCode = 0;
            __actionBookingAirTicketResultData.bActionType = 'U';
            __info.ActionBookingAirTicket(__actionBookingAirTicketResultData, ActionType.UPDATE, ref __bookingRid, ref _errorCode, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "ActionBookingAirTicket error: " + _msg);
        }


    }
}
