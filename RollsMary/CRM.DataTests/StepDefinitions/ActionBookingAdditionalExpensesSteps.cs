using CRM.Data.DataContext.BookingDataContext;
using CRM.Data.DataContext.ShareContext;
using CRM.Data.Helpers;
using CRM.Data.Infos.Booking;
using CRM.Data.Infos.Share;
using CRM.Data.RequestModels.Booking;
using CRM.Data.RequestModels.Share;
using CRM.Share.Global.Constants;
using CRM.Share.Model;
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
    public class ActionBookingAdditionalExpensesSteps {
        private BookingInfo __info = null;
        private CoreInfo __coreInfo = null;
        private BaseInfo __baseInfo = null;
        private ShareInfo __shareInfo = null;
        private long? __bookingRid = 0;
        private ActionBookingAdditionalExpensesRt __actionAdditionalExpensesResultData;
        private GetBookingResult __bookingResultData;
        private GetAdditionalExpenseResult __getAdditionalExpensesResultData;
        private GetAgentByAgentCode_UserControlResult __agentData;
        private GetRoomBookingDetailsResult __getRoomBookingResult;
        private Data.DataContext.ShareContext.GetAgentAuthList_ByAgentCodeInResult __accountOwner;
        GetPassengerDetailsByBookingId_BookingResult[] __relatedPassengerBookingTicketNo;
        private GetUnqualifiedResult __unqualifiedResultData; //= new GetUnqualifiedResult();
        private GetTaskSheetResult __taskSheetResultData;
        ObservableCollection<VoucherDetails> __voucherLstData;
        List<GetVoucherResult> __getVoucherData;
        ObservableCollection<Option> __taskTypeList = new ObservableCollection<Option>();
        ObservableCollection<Option> __subTaskTypeList = new ObservableCollection<Option>();
        ObservableCollection<Option> __statusLst = new ObservableCollection<Option>();
        ObservableCollection<Option> __paymentMethodLst = new ObservableCollection<Option>();
        ObservableCollection<Option> __currencyList = new ObservableCollection<Option>();
        ObservableCollection<Option> __expenseTypeLst = new ObservableCollection<Option>();
        ObservableCollection<Option> __giftReasonLst = new ObservableCollection<Option>();
        ObservableCollection<Option> __travelAgencyList = new ObservableCollection<Option>();
        ObservableCollection<GetSpaListResult> __spaLst = new ObservableCollection<GetSpaListResult>();
        ObservableCollection<Option> __expenseSubTypeLst = new ObservableCollection<Option>();
        List<mServiceCounterModel> __mServiceCounter = new List<mServiceCounterModel>();
        ObservableCollection<Option> __unqualifiedTypeLst;
        ObservableCollection<Option> __unqualifiedReasonLst;

        List<Option> __departmentList = new List<Option>();
        List<Option> __expenseList = new List<Option>();
        ObservableCollection<GetRestaurantSettings_BookingResult> __restaurantSettingsLst = new ObservableCollection<GetRestaurantSettings_BookingResult>();

        [Given(@"setup db instance for ActionBookingAdditionalExpenses")]
        public void GivenSetupDbInstanceForActionBookingAdditionalExpenses() {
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
            __actionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt();
            __actionAdditionalExpensesResultData.pBookingResult = new SetBookingResult();
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult = new GetAdditionalExpenseResult();
        }


        [Given(@"Load DropDown Data")]
        public void GivenLoadDropDownData() {
            string _msg = "";
            //load mLookup
            var _list = __coreInfo.GetCRMDBLookUp(new GetCRMDBLookupRt() { pLang = LoginInfo.wUsrSysLang }, ref _msg);

            Assert.IsTrue(_list != null && _list.Count > 0, "GetCRMDBLookup: no data loaded");
            _list.ForEach(e => SysInfo.mCRMDBLookup.Add(e.CastWithPropertyNames<mCRMLookupModel>()));
            Assert.IsTrue(SysInfo.mCRMDBLookup.Count > 0, "SysInfo.mCRMDBLookup: no record");
            __statusLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "ADDITIONAL_EXPENSES_STATUS").Select(item => new Option { Title = item.wTitle, Key = item.wCode.ToString() }));
            __paymentMethodLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "PAYMENT_TYPE").Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode.ToString() }));
            __currencyList.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "CURRENCY").Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode.ToString() }));

            //LoadExpenseType
            _msg = "";
            var _rt = new GetExpenseTypeRt() {
                pName = null,
                pwCode = null,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pwExpenseCategory = null,
                pStatus = "A",
                bIp = LoginInfo.wCurrentIp
            };
            var _list2 = __info.GetExpenseType(_rt, ref _msg);
            Assert.IsTrue(_list2 != null && _list2.Count > 0, "GetExpenseType: no data loaded");
            __expenseTypeLst.AddRange(_list2.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            //LoadGiftReason
            foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(x => x.wType == CRMConstant.GiftReason && x.wStatus == 'A').ToList()) {
                __giftReasonLst.Add(new Option { Title = result.wCode.Trim() + " - " + result.wTitle.Trim(), Key = result.wCode });
            }

            //LoadSupplier
            _msg = "";
            var _rt3 = new GetTravelAgencyListRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _list3 = __info.GetTravelAgencyList(_rt3, ref _msg);
            Assert.IsTrue(_list3 != null && _list3.Count > 0, "GetTravelAgencyList: no data loaded");
            __travelAgencyList.AddRange(_list3.Select(result => new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() }));

            //LoadSpa
            _msg = "";
            var _rt4 = new GetSpaListRt() {
                pStatus = string.Empty,
                bIp = LoginInfo.wCurrentIp
            };
            var _list4 = __info.GetSpaList(_rt4, ref _msg);
            Assert.IsTrue(_list4 != null && _list4.Count > 0, "GetSpaList: no data loaded");
            __spaLst = new ObservableCollection<GetSpaListResult>(_list4);

            //LoadRestaurantSettings
            _msg = "";
            var _rt5 = new GetRestaurantSettingsRt() {
                pStatus = "A",
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _list5 = __info.GetRestaurantSettings(_rt5, ref _msg);
            Assert.IsTrue(_list5 != null && _list5.Count > 0, "GetRestaurantSettings: no data loaded");
            __restaurantSettingsLst = new ObservableCollection<GetRestaurantSettings_BookingResult>(_list5);


            //GetServiceCounter
            _msg = "";
            var _list6 = __coreInfo.GetServiceCounter(ref _msg);
            Assert.IsTrue(_list6 != null && _list6.Count > 0, "GetServiceCounter: no data loaded");
            _list6.ToList().ForEach(e => __mServiceCounter.Add(e.CastWithPropertyNames<mServiceCounterModel>()));


            //Load expType
            _msg = "";
            var _list7 = __info.GetExpenseType(new GetExpenseTypeRt() { pName = null, pwCode = null, bPageSize = int.MaxValue, pwExpenseCategory = null, pStatus = "A", bIp = LoginInfo.wCurrentIp }, ref _msg);
            Assert.IsTrue(_list7 != null && _list7.Count > 0, "GetExpenseType: no data loaded");

            foreach (GetExpenseType_BookingResult _result in _list7.Where(obj => obj.wStatus == 'A')) {
                __expenseList.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.wCode.ToString(), KeyID = _result.RowID });
            }


            _msg = "";
            var _list8 = __coreInfo.GetDepartment(ref _msg);
            Assert.IsTrue(_list8 != null && _list8.Count > 0, "GetDepartment: no data loaded");
            var __lstRealDept = _list8.Where(x => (x.wUserLineGrp ?? string.Empty) == "" && x.wIsRealDept == 'Y').OrderBy(x => x.wSeqNo).Select(x => new Option() { Title = x.wCName, Key = x.wCode, KeyID = x.RowID }).ToList();
            if (_list8 != null && _list8.Count > 0) {
                __departmentList.AddRange(__lstRealDept.Select(result => new Option { Title = result.Key.Trim() + " - " + result.Title.Trim(), Key = result.Key.ToString() }));
            }

        }

        private ObservableCollection<Option> LoadExpenseSubType(long expenseTypeRid) {
            var _expenseSubTypeLst = new ObservableCollection<Option>();

            if (expenseTypeRid > 0) {
                var _rt = new GetExpenseSubtypeRt() {
                    wExpenseTypeId = expenseTypeRid,
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                string _msg = "";
                var _list = __info.GetExpenseSubtype(_rt, ref _msg);
                Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetExpenseSubtype error: " + _msg);
                _expenseSubTypeLst.AddRange(_list.Where(item => item.wStatus == 'A').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString(), KeyID = item.RowID }));
            }

            return _expenseSubTypeLst;
        }


        [Given(@"Set AgentCode '(.*)'")]
        public void GivenSetAgentCode(string agentCode) {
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


        [Given(@"Set BookingDetailObject")]
        public void GivenSetBookingDetailObject() {
            __actionAdditionalExpensesResultData.pBookingResult.wRefNo = this.__bookingResultData?.wRefNo;

            __actionAdditionalExpensesResultData.pBookingResult.wGUID = Guid.NewGuid();
            __actionAdditionalExpensesResultData.pBookingResult.wBookingType = BookingType.ADDITIONALEXPENSES.ToString();

            __actionAdditionalExpensesResultData.pBookingResult.wDebitCounterRid = __mServiceCounter.Select(x => x.RowID).FirstOrDefault();
            __actionAdditionalExpensesResultData.pBookingResult.wReqCounterRid = __mServiceCounter.Select(x => x.RowID).FirstOrDefault();
            __actionAdditionalExpensesResultData.pBookingResult.wAgentCode = __agentData.wAgentCode;

            __actionAdditionalExpensesResultData.pBookingResult.wReqAgentCodeIn = __agentData.wAgentCodeIn;

            __actionAdditionalExpensesResultData.pBookingResult.wDebitAgentCodeIn = __agentData.wAgentCodeIn;
            string _accountOwnerName = (!string.IsNullOrWhiteSpace(__accountOwner?.wCName)) ? __accountOwner.wCName : string.Empty;

            //确认户主，授权人
            __actionAdditionalExpensesResultData.pBookingResult.wApprovalAgentCodeIn = !string.IsNullOrWhiteSpace(_accountOwnerName) ? __accountOwner?.wAgentCodeIn : String.Empty;

            __actionAdditionalExpensesResultData.pBookingResult.wReqCustomerRid = 0;
            __actionAdditionalExpensesResultData.pBookingResult.wDebitCustomerRid = 0;

            __actionAdditionalExpensesResultData.pBookingResult.wReqDepartment = __departmentList.Where(x => x.Key == "IT").Select(x => x.Key).FirstOrDefault();//要求部门

            __actionAdditionalExpensesResultData.pBookingResult.wReqUserRid = 0;

            __actionAdditionalExpensesResultData.pBookingResult.wAsstBooker = _accountOwnerName;
            __actionAdditionalExpensesResultData.pBookingResult.wAssBookerTel = __accountOwner?.wTel ?? "";
            __actionAdditionalExpensesResultData.pBookingResult.wDepositAmt = 0;//消费按金
            __actionAdditionalExpensesResultData.pBookingResult.wDepositDebitDt = DateTime.Today;//按金日期
            __actionAdditionalExpensesResultData.pBookingResult.wBookingStatus = "P";

            __actionAdditionalExpensesResultData.pBookingResult.wCrtDt = DateTime.Now;
            __actionAdditionalExpensesResultData.pBookingResult.wCrtBy = LoginInfo.wUserRid ?? 0;
            __actionAdditionalExpensesResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid ?? 0;
            __actionAdditionalExpensesResultData.pBookingResult.wUpdDt = DateTime.Now;

            __actionAdditionalExpensesResultData.pBookingResult.wDebitDt = RollsMary.Share.Utils.Now;
            __actionAdditionalExpensesResultData.pBookingResult.wExpDt = RollsMary.Share.Utils.Now;
            __actionAdditionalExpensesResultData.pBookingResult.wGiftReasonCd = string.Empty;

            __actionAdditionalExpensesResultData.pBookingResult.wOtherReason = string.Empty;
            //if (new string[] { "RF", "CL" }.Contains(UcAdditionalExpensesDtlVM.ExpenseStatusId)) {
            //    __actionAdditionalExpensesResultData.pBookingResult.wCancelDt = UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDate;
            //    __actionAdditionalExpensesResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid;
            //    __actionAdditionalExpensesResultData.pBookingResult.wCancelReasonCd = UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelReason;
            //    __actionAdditionalExpensesResultData.pBookingResult.wOtherReason = UcAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason == null ? string.Empty : UcAdditionalExpensesDtlVM.UcDebitDateVM.wOtherReason;
            //    if (UcAdditionalExpensesDtlVM.ExpenseStatusId == "RF") {
            //        __actionAdditionalExpensesResultData.pBookingResult.wCancelDebitDt = UcAdditionalExpensesDtlVM.UcDebitDateVM.wCancelDebitDate;
            //    }
            //}

            __actionAdditionalExpensesResultData.pBookingResult.wUseTravelPkg = 'N';
            __actionAdditionalExpensesResultData.pBookingResult.wTravePkgRid = 0;
            __actionAdditionalExpensesResultData.pBookingResult.wEventCodeRid = 0;

            __actionAdditionalExpensesResultData.pBookingResult.wDeptFollwedCd = string.Empty;
            __actionAdditionalExpensesResultData.pBookingResult.wStaffTelephone = string.Empty;
            __actionAdditionalExpensesResultData.pBookingResult.wStaffFollwedRid = -1;
            __actionAdditionalExpensesResultData.pBookingResult.wAsstBookerEmail = string.Empty;
            __actionAdditionalExpensesResultData.pBookingResult.wOwnerAuthTelephone = string.Empty;
        }

        [Given(@"Set AdditionalExpensesDetails")]
        public void GivenSetAdditionalExpensesDetails() {
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.RowID = 0;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingRid = 0;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wRoomBookingRid = -1;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingRefRid = 0; // for this Additional Exp wBookingRefRid = wBookingId
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wUnqualifiedRid = 0;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wStatus = 'A';
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wCost = 0;

            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wCurrcode = "HKD";
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wExpAmt = 100;

            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wExpenseType = __expenseList.OrderBy(x => x.Key).Select(x => x.KeyID ?? 0).FirstOrDefault();
           // __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wExpenseTypeName = __expenseList.OrderBy(x => x.Key).Select(x => x.Title).FirstOrDefault();
            var subTypes = LoadExpenseSubType(__actionAdditionalExpensesResultData.pAdditionalExpenseResult.wExpenseType);

            if (subTypes.Count > 0) {
                __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wExpenseSubtype = subTypes.Select(x => x.KeyID ?? 0).First();
            } else {
                __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wExpenseSubtype = 0;
            }


            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wIsUseBlackCard = 'N';

            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wOrderNo = string.Empty;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wPaymentMethod = "DA";
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wReceiptNo = string.Empty;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wSpaRid = -1;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wRestaurantRid = -1;

            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wTravelAgencyRid = 0;

            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wRemark = "";

            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wReceiptNo = string.Empty;

            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wSeqNo = 0;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingStatus = "P";
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wTotalAmt = 100;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wCrtBy = LoginInfo.wUserRid ?? 0;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wCrtDt = DateTime.Now;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wUpdBy = LoginInfo.wUserRid ?? 0;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wUpdDt = DateTime.Now;

        }

        [Given(@"Set VoucherList")]
        public void GivenSetVoucherList() {
            //ScenarioContext.Current.Pending();
        }

        [When(@"I press save")]
        public void WhenIPressSave() {
            //throw new Exception("test");
            if (__actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingStatus.Equals("CL") || __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingStatus.Equals("RF") || __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingStatus.Equals("UQ")) {
                if (__actionAdditionalExpensesResultData.pVoucherLst != null && __actionAdditionalExpensesResultData.pVoucherLst.Count > 0) {
                    __actionAdditionalExpensesResultData.pVoucherLst.Select(c => { c.wStatus = "T"; return c; }).ToList();
                }
            }

            //获取扣數櫃台的貨
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wCurrcode = __mServiceCounter.FirstOrDefault(x => x.RowID == __actionAdditionalExpensesResultData.pBookingResult.wDebitCounterRid)?.wCurrCode ?? "HKD";

            ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
            _rt = __actionAdditionalExpensesResultData;
            _rt.bActionType = 'I';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = Guid.NewGuid().ToString();
            _rt.bIp = "Test";

            if (_rt.pAdditionalExpenseResult.wStatus == '\0') {
                _rt.pAdditionalExpenseResult.wStatus = 'A';
            }

            _rt.pAdditionalExpenseResult.wPersonRid = string.Empty;

            int? _errorCode = 0;
            string _msg = "";
            __info.ActionBookingAdditionalExpenses(_rt, ActionType.INSERT, ref __bookingRid, ref _errorCode, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "ActionAccountRelationshipsAnalysis error: " + _msg);

        }

        [Then(@"the result should return Booking Id")]
        public void ThenTheResultShouldReturnBookingId() {
            Assert.IsTrue(__bookingRid > 0, "no return booking id");

            __actionAdditionalExpensesResultData.pBookingResult.RowID = __bookingRid ?? 0;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingRid = __bookingRid ?? 0;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingRefRid = __bookingRid ?? 0;

            //Get RowID and old status for updating in later stage 
            //GetAdditionalExpenseByBookingRid
            string _msg = "";
            GetAdditionalExpenseByBookingRidRt pRt = new GetAdditionalExpenseByBookingRidRt();
            pRt.pBookingRid = __bookingRid ?? 0;
            List< GetAdditionalExpenseByBookingRidResult> _rtnList =  __info.GetAdditionalExpenseByBookingRid(pRt, ref _msg);
            Assert.IsTrue(_rtnList.Count >0, "ActionAccountRelationshipsAnalysis error: " + _msg);
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.RowID = _rtnList[0].RowID;
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wOldBookingStatus = _rtnList[0].wBookingStatus;
        }

        [Given(@"load voucher list for adding")]
        public void GivenLoadVoucherListForAdding() {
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
                    _rt.wTicketType = "ADDITIONALEXPENSES";
                    _rt.wSeqNo = 1;
                    _rt.wStatus = "I";
                    _rt.wCrtDt = DateTime.Now;
                    _rt.wCrtBy = LoginInfo.wUserRid ?? 0;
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
                __actionAdditionalExpensesResultData.pVoucherLst = _list;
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

        [Given(@"add task sheet for booking")]
        public void GivenAddTaskSheetForBooking() {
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


        [Then(@"I press save again")]
        public void ThenIPressSaveAgain() {
            if (__actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingStatus.Equals("CL") || __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingStatus.Equals("RF") || __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingStatus.Equals("UQ")) {
                if (__actionAdditionalExpensesResultData.pVoucherLst != null && __actionAdditionalExpensesResultData.pVoucherLst.Count > 0) {
                    __actionAdditionalExpensesResultData.pVoucherLst.Select(c => { c.wStatus = "T"; return c; }).ToList();
                }
            }

            //获取扣數櫃台的貨
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wCurrcode = __mServiceCounter.FirstOrDefault(x => x.RowID == __actionAdditionalExpensesResultData.pBookingResult.wDebitCounterRid)?.wCurrCode ?? "HKD";

            ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
            _rt = __actionAdditionalExpensesResultData;
            _rt.bActionType = 'U';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = Guid.NewGuid().ToString();
            _rt.bIp = "Test";

            if (_rt.pAdditionalExpenseResult.wStatus == '\0') {
                _rt.pAdditionalExpenseResult.wStatus = 'A';
            }

            _rt.pAdditionalExpenseResult.wPersonRid = string.Empty;

            int? _errorCode = 0;
            string _msg = "";
            __info.ActionBookingAdditionalExpenses(_rt, ActionType.UPDATE, ref __bookingRid, ref _errorCode, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "Update ActionAccountRelationshipsAnalysis error: " + _msg);
        }


        [Given(@"load record by booking id for unqualify")]
        public void GivenLoadRecordByBookingIdForUnqualify() {
            //ScenarioContext.Current.Pending();
            LoadBookingData();
            //LoadAdditionalExpense();
            LoadUnqualifiedType();
            __unqualifiedResultData = new GetUnqualifiedResult() {
                wAgentCodeIn = __agentData.wAgentCodeIn,
                wBookingRid = __bookingRid ?? 0,
                wBookingType = "eBooking",
                wUnqualifiedStatus = "ACTIVE",
                wStatus = 'A',
                wDeptCd = "IT",
                wCounterRid = __mServiceCounter.Select(x => x.RowID).FirstOrDefault(),
                wCompNo = __mServiceCounter.Where(q => q.RowID == __mServiceCounter.Select(x => x.RowID).FirstOrDefault()).Select(q => q.wRollexCompNo).FirstOrDefault()
            };

            var selectedType = __unqualifiedTypeLst.Select(x => x.Key).First();
            LoadUnqualifiedReason(selectedType);
            __unqualifiedResultData.wUnqualifiedType = selectedType;
            __unqualifiedResultData.wReason = __unqualifiedReasonLst.Select(x => x.Key).First();

            __unqualifiedResultData.wUpdBy = LoginInfo.wUserRid ?? 0;
            __unqualifiedResultData.wUpdDt = DateTime.UtcNow.AddHours(8);
            __unqualifiedResultData.wCrtBy = LoginInfo.wUserRid ?? 0;
            __unqualifiedResultData.wCrtDt = DateTime.UtcNow.AddHours(8);
            __unqualifiedResultData.wDetails = "UnitTest";
            __unqualifiedResultData.wFollowUpDetails = "UnitTest";
        }

        [Given(@"set Unqualified record")]
        public void GivenSetUnqualifiedRecord() {
            string _msg = "";
            int? _errorCode = 0;
            SetUnqualifiedRt _rt = new SetUnqualifiedRt();
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bIp = LoginInfo.wCurrentIp;
            GetUnqualifiedResult[] _lst = new GetUnqualifiedResult[1];
            _lst[0] = __unqualifiedResultData;
            _rt.pLst = _lst.ToList();
            _rt.bActionType = 'I';
            var _list = __shareInfo.SetUnqualified(_rt, ref _errorCode, ref _msg);

            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode) && _list != null, "SetUnqualified error: " + _msg);

            __unqualifiedResultData.RowID = _list.Select(x => x.RowID).FirstOrDefault();
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingStatus = "UQ";
            __actionAdditionalExpensesResultData.pBookingResult.wDepositAmt = 0;
        }


        private void LoadUnqualifiedType() {
            __unqualifiedTypeLst = new ObservableCollection<Option>();
            if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "UNQUALIFIED_TYPE").ToList())
                    __unqualifiedTypeLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            Assert.IsTrue(__unqualifiedTypeLst.Count > 0, "LoadUnqualifiedType: no data");
        }

        private void LoadUnqualifiedReason(string pUnqualifiedType) {
            //IsBusy = true;
            __unqualifiedReasonLst = new ObservableCollection<Option>();
            if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "UNQUALIFIED_REASON" && obj.wParentCode == pUnqualifiedType).ToList())
                    __unqualifiedReasonLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            Assert.IsTrue(__unqualifiedReasonLst.Count > 0, "LoadUnqualifiedReason: no data");
        }

        private void LoadBookingData() {
            var _rt = new GetBookingRt() {
                pBookingId = __bookingRid ?? 0,
                bIp = LoginInfo.wCurrentIp
            };
            string _msg = "";
            var _list = __info.GetBooking(_rt, ref _msg);
            Assert.IsTrue(_list != null && _list.Count > 0, "GetBooking: no data loaded");
            __bookingResultData = _list.First();

            __actionAdditionalExpensesResultData.pBookingResult.RowID = __bookingResultData.RowID;
            __actionAdditionalExpensesResultData.pBookingResult.wApprovalAgentCodeIn = __bookingResultData.wApprovalAgentCodeIn;
            __actionAdditionalExpensesResultData.pBookingResult.wAssBookerTel = __bookingResultData.wAssBookerTel;
            __actionAdditionalExpensesResultData.pBookingResult.wAsstBooker = __bookingResultData.wAsstBooker;
            __actionAdditionalExpensesResultData.pBookingResult.wBookingType = __bookingResultData.wBookingType;
            //__actionAdditionalExpensesResultData.pBookingResult.wBookingStatus = __boo
            __actionAdditionalExpensesResultData.pBookingResult.wCancelBy = __bookingResultData.wCancelBy;
            __actionAdditionalExpensesResultData.pBookingResult.wCancelDebitDt = __bookingResultData.wCancelDebitDt;
            __actionAdditionalExpensesResultData.pBookingResult.wCancelDt = __bookingResultData.wCancelDt;
            __actionAdditionalExpensesResultData.pBookingResult.wCancelReasonCd = __bookingResultData.wCancelReasonCd;
            __actionAdditionalExpensesResultData.pBookingResult.wOtherReason = __bookingResultData.wOtherReason == null ? string.Empty : __bookingResultData.wOtherReason;
            __actionAdditionalExpensesResultData.pBookingResult.wCrtBy = __bookingResultData.wCrtBy;
            __actionAdditionalExpensesResultData.pBookingResult.wCrtDt = __bookingResultData.wCrtDt;
            __actionAdditionalExpensesResultData.pBookingResult.wDebitAgentCodeIn = __bookingResultData.wDebitAgentCodeIn;
            __actionAdditionalExpensesResultData.pBookingResult.wDebitCounterRid = __bookingResultData.wDebitCounterRid;
            __actionAdditionalExpensesResultData.pBookingResult.wDebitCustomerRid = __bookingResultData.wDebitCustomerRid;
            __actionAdditionalExpensesResultData.pBookingResult.wDepositAmt = __bookingResultData.wDepositAmt;
            __actionAdditionalExpensesResultData.pBookingResult.wDepositDebitDt = __bookingResultData.wDepositDebitDt ?? DateTime.Today;
            __actionAdditionalExpensesResultData.pBookingResult.wDebitDt = __bookingResultData.wDebitDt;
            __actionAdditionalExpensesResultData.pBookingResult.wExpDt = __bookingResultData.wExpDt;
            __actionAdditionalExpensesResultData.pBookingResult.wGUID = __bookingResultData.wGUID;
            __actionAdditionalExpensesResultData.pBookingResult.wGiftReasonCd = __bookingResultData.wGiftReasonCd;
            __actionAdditionalExpensesResultData.pBookingResult.wRefNo = __bookingResultData.wRefNo;
            __actionAdditionalExpensesResultData.pBookingResult.wReqAgentCodeIn = __bookingResultData.wReqAgentCodeIn;
            __actionAdditionalExpensesResultData.pBookingResult.wReqCounterRid = __bookingResultData.wReqCounterRid;
            __actionAdditionalExpensesResultData.pBookingResult.wReqCustomerRid = __bookingResultData.wReqCustomerRid;
            __actionAdditionalExpensesResultData.pBookingResult.wReqDepartment = __bookingResultData.wReqDepartment;
            __actionAdditionalExpensesResultData.pBookingResult.wReqUserRid = __bookingResultData.wReqUserRid;
            __actionAdditionalExpensesResultData.pBookingResult.wUpdBy = __bookingResultData.wUpdBy;
            __actionAdditionalExpensesResultData.pBookingResult.wUpdDt = __bookingResultData.wUpdDt;

            __actionAdditionalExpensesResultData.pBookingResult.wUseTravelPkg = __bookingResultData.wUseTravelPkg;
            __actionAdditionalExpensesResultData.pBookingResult.wTravePkgRid = __bookingResultData.wTravePkgRid;
            __actionAdditionalExpensesResultData.pBookingResult.wEventCodeRid = __bookingResultData.wEventCodeRid;

            __actionAdditionalExpensesResultData.pBookingResult.wDeptFollwedCd = __bookingResultData.wDeptFollwedCd;
            __actionAdditionalExpensesResultData.pBookingResult.wStaffTelephone = __bookingResultData.wStaffTelephone;
            __actionAdditionalExpensesResultData.pBookingResult.wStaffFollwedRid = __bookingResultData.wStaffFollwedRid;
            __actionAdditionalExpensesResultData.pBookingResult.wAsstBookerEmail = __bookingResultData.wAsstBookerEmail;
            __actionAdditionalExpensesResultData.pBookingResult.wOwnerAuthTelephone = __bookingResultData.wOwnerAuthTelephone;
        }

        //private void LoadAdditionalExpense() {
        //    var _rt = new  GetAdditionalExpenseLstRt () {
        //        pwBookingId = __bookingRid ?? 0,
        //        bLangCd = LoginInfo.wUsrSysLang,
        //        bIp = LoginInfo.wCurrentIp
        //    };
        //    string _msg = "";
        //    var _list = __info.GetAdditionalExpense(_rt, ref _msg);
        //    Assert.IsTrue(_list != null && _list.Count > 0, "GetAdditionalExpense: no data loaded");
        //    __getAdditionalExpensesResultData = _list.First();
        //    __actionAdditionalExpensesResultData.pAdditionalExpenseResult = __getAdditionalExpensesResultData;
        //}

        private void LoadVoucherData() {
            var _rt = new GeteVoucherRt() {
                pwBookingRid = __bookingRid ?? 0,
                bIp = LoginInfo.wCurrentIp
            };

            string _msg = "";
            var _list = __info.GeteVoucher(_rt, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GeteVoucher error: " + _msg);
            if (_list?.Count > 0) {
                __voucherLstData = new ObservableCollection<VoucherDetails>(_list.Select(item =>
                        new VoucherDetails {
                            RowID = item.RowID,
                            wBookingRid = item.wBookingRid,
                            wVoucherRid = item.wVoucherRid,
                            wVoucherNo = item.wVoucherNo,
                            wVoucherType = item.wVoucherType,
                            wAmount = item.wAmount,
                            wServiceCounterName = item.wServiceCounterName,
                            wServiceCounterRid = item.wServiceCounterRid,
                            wLineGrp = item.wLineGrp,
                            wCurrCode = item.wCurrCode,
                            wRemark = item.wRemark,
                            wTicketType = item.wVoucherType,
                            wSeqNo = item.wSeqNo,
                            wStatus = item.wStatus,
                            wCrtDt = item.wCrtDt,
                            wCrtBy = item.wCrtBy,
                            wUpdBy = item.wUpdBy,
                            wUpdDt = item.wUpdDt
                        }));
            } else {
                __voucherLstData = new ObservableCollection<VoucherDetails>();
            }
        }

        //private void LoadPassengerLink() {
        //    if (__getAdditionalExpensesResultData == null
        //        || __getAdditionalExpensesResultData.wBookingRid <= 0
        //        || __getAdditionalExpensesResultData.wBookingRefRid <= 0
        //        || string.IsNullOrWhiteSpace(__getAdditionalExpensesResultData.wPersonRid) // 沒有關聯到客人，不Call api
        //        || __getAdditionalExpensesResultData.wPersonRid == "0"
        //        || __getAdditionalExpensesResultData.wPersonRid == "-1"
        //        || (!string.IsNullOrEmpty(__getAdditionalExpensesResultData.wBookingType) && __getAdditionalExpensesResultData.wBookingRid == __getAdditionalExpensesResultData.wBookingRefRid)

        //        ) {
        //        return;
        //    }//ActionAdditionalExpenses


        //    long _bookingRid = __getAdditionalExpensesResultData.wBookingRid;
        //    string _bookingType = __getAdditionalExpensesResultData.wParentBookingType;

        //    if (__getAdditionalExpensesResultData.wParentBookingType == "CHK_IN_SVC")
        //        _bookingType = "CS";
        //    else if (__getAdditionalExpensesResultData.wParentBookingType == "TOUR")
        //        _bookingType = "TOURGUIDE";
        //    else if (__getAdditionalExpensesResultData.wParentBookingType == "HOTEL")
        //        _bookingRid = __getAdditionalExpensesResultData.wRoomBookingRid;


        //    var _rt = new GetPassengerDetailsByBookingIdRt() {
        //        pBookingRid = _bookingRid,
        //        pwType = _bookingType,
        //        pwLangCd = LoginInfo.wUsrSysLang,
        //        bIp = LoginInfo.wCurrentIp
        //    };
        //    string _msg = "";
        //    var _list = __info.GetPassengerDetailsByBookingId(_rt, ref _msg);
        //    Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetPassengerDetailsByBookingId error: " + _msg);
        //    var pPersonRidStr = __getAdditionalExpensesResultData?.wPersonRid;
        //    if (_list.Count > 0 && !string.IsNullOrWhiteSpace(pPersonRidStr)) {
        //        string[] bookingType = new[] { "AIRTICKET", "CS", "HELI", "FERRY", "TRAVEL_PACKAGE", "PP", "VISA", "PICKUPSERVICE", "TOURGUIDE", "HOTEL" };
        //        foreach (var result in _list) {
        //            result.wPersonRole = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "PERSON_ROLE" && x.wCode == result.wPersonRole.Trim())?.wTitle;
        //            result.wPersonTravelDocTypeName = bookingType.Contains(result.wPersonTravelDocTypeName) ? result.wPersonTravelDocTypeName : SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "ID_TYPE" && x.wCode == result.wPersonTravelDocTypeName.Trim())?.wTitle;
        //        }

        //        //过滤非本消费的客户
        //        __relatedPassengerBookingTicketNo = _list.Where(item => pPersonRidStr.Contains(item.wPersonRid.ToString()) == true).Select(item => new GetPassengerDetailsByBookingId_BookingResult {
        //            //ExtensionData = item.ExtensionData,
        //            RowID = item.RowID,
        //            wAccount = item.wAccount,
        //            wAgentCode_Display = item.wAgentCode_Display,
        //            wAirlineId = item.wAirlineId,
        //            wAirportTravelClass = item.wAirportTravelClass,
        //            wAirTicketBookingRid = item.wAirTicketBookingRid,
        //            wAirTicketGroupBookingRid = item.wAirTicketGroupBookingRid,
        //            wAmount = item.wAmount,
        //            wApplicationStatus = item.wApplicationStatus,
        //            wApplicationType = item.wApplicationType,
        //            wArrivalAirport = item.wArrivalAirport,
        //            wArrivalTime = item.wArrivalTime,
        //            wBookingRid = item.wBookingRid,
        //            wCancelBy = item.wCancelBy,
        //            wCancelDebitDt = item.wCancelDebitDt,
        //            wCancelDt = item.wCancelDt,
        //            wCancelReasonCd = item.wCancelReasonCd,
        //            wCasinoCardRid = item.wCasinoCardRid,
        //            wChangeOrderCount = item.wChangeOrderCount,
        //            wChangeOrderStatus = item.wChangeOrderStatus,
        //            wCheckInServiceBookingRid = item.wCheckInServiceBookingRid,
        //            wCheckInServiceOrderNo = item.wCheckInServiceOrderNo,
        //            wClientBookingId = item.wClientBookingId,
        //            wClientTicketNo = item.wClientTicketNo,
        //            wCName = item.wCName,
        //            wCost = item.wCost,
        //            wCrtBy = item.wCrtBy,
        //            wCrtDt = item.wCrtDt,
        //            wDepartFlightNo = item.wDepartFlightNo,
        //            wDepartureAirport = item.wDepartureAirport,
        //            wDepartureTime = item.wDepartureTime,
        //            wDestination = item.wDestination,
        //            wEName = item.wEName,
        //            wExpiryDt = item.wExpiryDt,
        //            wGender = item.wGender,
        //            wIsLessThanHalfYear = item.wIsLessThanHalfYear,
        //            wIsValidDateLessThanSixMnth = item.wIsValidDateLessThanSixMnth,
        //            wIsWaiting = item.wIsWaiting,
        //            wNickname = item.wNickname,
        //            WOrderNo = item.WOrderNo,
        //            wOtherReason = item.wOtherReason,
        //            wPassengerBookingStatus = item.wPassengerBookingStatus,
        //            wPassengerSeqNo = item.wPassengerSeqNo,
        //            wPersonRid = item.wPersonRid,
        //            wPersonRole = item.wPersonRole,
        //            wPersonStatus = item.wPersonStatus,
        //            wPersonTravelDocNo = item.wPersonTravelDocNo,
        //            wPersonTravelDocRid = item.wPersonTravelDocRid,
        //            wPersonTravelDocTypeName = item.wPersonTravelDocTypeName,
        //            wPrivatePlaneBookingId = item.wPrivatePlaneBookingId,
        //            wRecordCount = item.wRecordCount,
        //            wRefNo = item.wRefNo,
        //            wRefRid = item.wRefRid,
        //            wRemark = item.wRemark,
        //            wRequesterAcc = item.wRequesterAcc,
        //            wReturnDepartureTime = item.wReturnDepartureTime,
        //            wRoomBookingRid = item.wRoomBookingRid,
        //            wRouteRid = item.wRouteRid,
        //            wSeqNo = item.wSeqNo,
        //            wStatus = item.wStatus,
        //            wTakeOffDt = item.wTakeOffDt,
        //            wType = item.wType,
        //            wUpdBy = item.wUpdBy,
        //            wUpdDt = item.wUpdDt
        //        }).ToArray();
        //    }
        //}

        private void LoadRoomBookingData(long pRoomBookingRid) {
            var _rt = new GetRoomBookingDetailsRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pRoomBookingRID = pRoomBookingRid,
                bIp = LoginInfo.wCurrentIp
            };
            string _msg = "";
            var _list = __info.GetRoomBookingDetails(_rt, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg), "GetRoomBookingDetails error: " + _msg);

            if (_list != null && _list.Count > 0) {
                __getRoomBookingResult = _list.First();

            }
        }

        [When(@"I unquilifed the booking")]
        public void WhenIUnquilifedTheBooking() {
            if (__actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingStatus.Equals("CL") || __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingStatus.Equals("RF") || __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wBookingStatus.Equals("UQ")) {
                if (__actionAdditionalExpensesResultData.pVoucherLst != null && __actionAdditionalExpensesResultData.pVoucherLst.Count > 0) {
                    __actionAdditionalExpensesResultData.pVoucherLst.Select(c => { c.wStatus = "T"; return c; }).ToList();
                }
            }

            //获取扣數櫃台的貨
            __actionAdditionalExpensesResultData.pAdditionalExpenseResult.wCurrcode = __mServiceCounter.FirstOrDefault(x => x.RowID == __actionAdditionalExpensesResultData.pBookingResult.wDebitCounterRid)?.wCurrCode ?? "HKD";

            ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
            _rt = __actionAdditionalExpensesResultData;
            _rt.bActionType = 'U';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bNonceToken = Guid.NewGuid().ToString();
            _rt.bIp = "Test";

            if (_rt.pAdditionalExpenseResult.wStatus == '\0') {
                _rt.pAdditionalExpenseResult.wStatus = 'A';
            }

            _rt.pAdditionalExpenseResult.wPersonRid = string.Empty;

            int? _errorCode = 0;
            string _msg = "";
            __info.ActionBookingAdditionalExpenses(_rt, ActionType.UPDATE, ref __bookingRid, ref _errorCode, ref _msg);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "Update ActionAccountRelationshipsAnalysis error: " + _msg);
        }

        [Then(@"the result of unquilify should be OK")]
        public void ThenTheResultOfUnquilifyShouldBeOK() {
            //ScenarioContext.Current.Pending();
        }


    }
}
