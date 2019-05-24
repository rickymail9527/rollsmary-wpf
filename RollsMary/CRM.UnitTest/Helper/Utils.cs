using CRM.UnitTest.BaseService;
using CRM.UnitTest.BookingService;
using CRM.UnitTest.Master.ServiceCounter;
using CRM.UnitTest.MasterService;
using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.UnitTest.Helper {
    public class Utils : ServiceBase {

        public static GetLookUpResult[] mLookup;

        public static long LoginUsrId;

        public Utils() {
            if (mLookup == null || mLookup.Count() == 0)
                mLookup = GetmLookUp();

            if (LoginUsrId == 0) {
                LoginUsrId = GetUserId();
            }

        }

        public long GetServiceCounterId() {
            GetServiceCounterRp _rp = MasterClient().GetServiceCounter(GetServiceCounterObject.GetAllRecordsObject(), UtilConstantString.LangCd_EN_GB);
            if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {

                return _rp.wLst.FirstOrDefault().RowID;
            }

            return 0;
        }

        public long GetEventCodeId() {
            GetEventCodeRt _rt = new GetEventCodeRt();
            _rt.bLangCd = UtilConstantString.LangCd_EN_GB;
            _rt.pwStatus = 'A';
            GetEventCodeRp _rp = MasterClient().GetEventCode(_rt);
            if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                return _rp.wLst.FirstOrDefault().RowID;
            }

            return 0;
        }

        public long GetUserId() {
            GetUserRt _rt = new GetUserRt();
            _rt.pUsrID = " ";
            _rt.pLineGrp = "N";
            GetUserRp _rp = BaseClient().GetUser(_rt);
            if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {

                return _rp.wLst.FirstOrDefault().RowID;
            }

            return 0;
        }

        public string GetDeptStaffFollwed(string pAccountRequested, bool isDept) {
            GetDeptFollowUserRp _rp = ShareClient().GetDeptFollowUsers(new GetDeptFollowUserRt { pAgentCodeIn = pAccountRequested });
            if (_rp.msg.Equals("OK") && _rp.wLst.Count() > 0) {
                if (isDept)
                    return _rp.wLst[0].wDeptCode;
                else
                    return _rp.wLst[0].wUsrRid.ToString();
            }
            return string.Empty;
        }

        public long GetReqUserId(string pDepartmentRequested) {
            var _rp = ShareClient().GetMUsers_ByDept(new GetMUsers_ByDeptRt { pDept = pDepartmentRequested, pStatus = "ACTIVE", bLangCd = UtilConstantString.LangCd_EN_GB });
            if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                return _rp.wLst.FirstOrDefault().RowID;
            }

            return 0;
        }

        public long GetRouteIdByVehicleType(string pType) {
            long _route = 0;

            GetRouteRp _rp = ShareClient().GetRoute(new GetRouteRt() { pwLangCd = UtilConstantString.LangCd_EN_GB, pwStatus = "A" });
            if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                var _result = _rp.wLst.Where(item => item.wVehicle == pType).FirstOrDefault();
                if (_result != null)
                    return _result.RowID;
            }

            return _route;
        }

        public string GetLookupCodeDefault(string pType) {
            string _result = string.Empty;
            List<MasterService.GetLookUpResult> _lookpResult = GetmLookUpByType(pType);
            if (_lookpResult != null && _lookpResult.Count() > 0)
                _result = _lookpResult.FirstOrDefault().wCode;

            return _result;
        }

        public string GetAgentCodeInByAccount(string pAgentCode) {

            GetAgentAuthList_AgentCodeRt _rt = new GetAgentAuthList_AgentCodeRt();
            _rt.pAgentCode = pAgentCode;
            _rt.bLangCd = UtilConstantString.LangCd_EN_GB;
            GetAgentAuthList_AgentCodeRp _rp = ShareClient().GetAgentAuthList_AgentCode(_rt);
            if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                return _rp.wLst.FirstOrDefault().wAgentCodeIn;
            }

            return string.Empty;
        }

        public string GetAgentCodeByAccount(string pAgentCode) {

            GetAgentAuthList_AgentCodeRt _rt = new GetAgentAuthList_AgentCodeRt();
            _rt.pAgentCode = pAgentCode;
            _rt.bLangCd = UtilConstantString.LangCd_EN_GB;
            GetAgentAuthList_AgentCodeRp _rp = ShareClient().GetAgentAuthList_AgentCode(_rt);
            if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                return _rp.wLst.FirstOrDefault().wAgentCodeIn;
            }

            return string.Empty;
        }

        public long GetOwnerByAccount(string pAgentCode) {

            GetAgentAuthList_AgentCodeRt _rt = new GetAgentAuthList_AgentCodeRt();
            _rt.pAgentCode = pAgentCode;
            _rt.bLangCd = UtilConstantString.LangCd_EN_GB;
            GetAgentAuthList_AgentCodeRp _rp = ShareClient().GetAgentAuthList_AgentCode(_rt);
            if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                _rp.wLst = _rp.wLst.Where(item => item.wAuthIdentity == AUTH_IDENTITY.OWNER).ToArray();
                if (_rp.wLst != null && _rp.wLst.Count() > 0)
                    return Convert.ToInt64(_rp.wLst.FirstOrDefault().wAgentCodeIn);
            }

            return 0;
        }

        public List<GetLookUpResult> GetmLookUpByType(string pType) {

            if (mLookup != null && mLookup.Count() > 0) {
                return mLookup.Where(item => item.wType == pType).ToList();
            }

            return null;
        }

        public long GetTravelPackageId() {

            return BookingClient().GetBookingTravelPackage(new BookingService.GetBookingTravelPackageRt() {
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = "en-GB"
            }).wLst.First().RowID;
        }

        public long GetPersonByAgentCode(string wAgentCode) {
            var objPersonRt = new GetPersonRt {
                pwAgentCodeIn = wAgentCode,
                pwCName = null,
                pwRole = null,
                pwStatus = 'A',
                pwLangCd = UtilConstantString.LangCd_EN_GB,
                pwIsCompanyAgentCode = false,
                bPageNum = 1,
                bPageSize = 99999
            };
            GetPersonRp _personRp = ShareClient().GetPerson(objPersonRt);

            return _personRp.wLst.First().RowID;
        }

        #region Insert

        public long GetDocumentRefId() {
            GetDocumentByRefTableRt _rt = new GetDocumentByRefTableRt() {
                pRefTable = "eBooking",//"eBooking",
                pType = "",
                bPageSize = 99999,
                bPageNum = 1,
                pRefRID = 10000000011702,

            };
            GetDocumentByRefTableRp _u = ShareClient().GetDocumentByRefTable(_rt);

            return _u.pLst.First().RowID;
        }

        public SetPassengerDetailsResult[] GetPersonInformation(long id, string pBookingType) {
            GetPassengerDetailsByBookingIdRp _clientList = ShareClient().GetPassengerDetailsByBookingId(new GetPassengerDetailsByBookingIdRt() { pBookingRid = id, pwType = pBookingType, pwLangCd = UtilConstantString.LangCd_EN_GB });
            List<SetPassengerDetailsResult> _setPassengerDetailsLst = new List<SetPassengerDetailsResult>();

            if (_clientList.msg.Equals("OK")) {
                var getPassengerDetailsByBookingIdResult = new ObservableCollection<GetPassengerDetailsByBookingIdResult>(_clientList.wLst);

                foreach (GetPassengerDetailsByBookingIdResult result in getPassengerDetailsByBookingIdResult) {
                    SetPassengerDetailsResult _setPassengerDetailsResult = new SetPassengerDetailsResult();
                    _setPassengerDetailsResult.RowID = result.RowId;
                    _setPassengerDetailsResult.wBookingRid = result.wBookingRid;
                    _setPassengerDetailsResult.wCheckInServiceBookingRid = result.wCheckInServiceBookingRid;
                    _setPassengerDetailsResult.wAirTicketGroupBookingRid = result.wAirTicketGroupBookingRid;
                    _setPassengerDetailsResult.wAirTicketBookingRid = result.wAirTicketBookingRid;
                    _setPassengerDetailsResult.wClientTicketNo = result.wClientTicketNo;
                    _setPassengerDetailsResult.wAirlineId = result.wAirlineId;
                    _setPassengerDetailsResult.wDepartFlightNo = result.wDepartFlightNo;
                    _setPassengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                    _setPassengerDetailsResult.wDestination = result.wDestination;
                    _setPassengerDetailsResult.wPrivatePlaneBookingId = result.wPrivatePlaneBookingId;
                    _setPassengerDetailsResult.wClientBookingId = result.wClientBookingId;
                    _setPassengerDetailsResult.wRequesterAcc = result.wRequesterAcc;
                    _setPassengerDetailsResult.wPersonRid = result.wPersonRid;
                    _setPassengerDetailsResult.wPersonTravelDocRid = result.wPersonTravelDocRid;
                    _setPassengerDetailsResult.wRemark = result.wRemark;
                    _setPassengerDetailsResult.wStatus = result.wStatus;
                    _setPassengerDetailsResult.wCrtBy = result.wCrtBy;
                    _setPassengerDetailsResult.wCrtDt = result.wCrtDt;
                    _setPassengerDetailsResult.wUpdDt = result.wUpdDt;
                    _setPassengerDetailsResult.wUpdBy = result.wUpdBy;
                    _setPassengerDetailsResult.wType = result.wType;
                    _setPassengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth;
                    _setPassengerDetailsResult.wIsWaiting = 'N';
                    _setPassengerDetailsResult.wOtherReason = result.wOtherReason == null ? string.Empty : result.wOtherReason;
                    _setPassengerDetailsResult.wRefRid = result.wRefRid;
                    _setPassengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo;
                    _setPassengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                    _setPassengerDetailsResult.wRouteRid = result.wRouteRid;
                    _setPassengerDetailsResult.wOrderNo = string.Empty;
                    _setPassengerDetailsLst.Add(_setPassengerDetailsResult);
                }
                return _setPassengerDetailsLst.ToArray();
            } else {
                throw new Exception(_clientList.msg);
            }
        }

        public AdditionalExpensesResult GetAdditionalExpenseModelForInsert(long bookingId) {
            return new AdditionalExpensesResult {
                bActionType = 'A',
                bUsrId = LoginUsrId.ToString(),
                SetAdditionalExpenses = new SetAdditionalExpensesResult() {
                    wBookingRefRid = bookingId,
                    wBookingRid = bookingId,
                    wBookingStatus = "A",
                    wCost = 0,
                    wPaymentMethod = GetLookupCodeDefault(UtilConstantString.PAYMENT_TYPE),
                    wCrtBy = LoginUsrId,
                    wCrtDt = DateTime.Now,
                    wCurrcode = GetLookupCodeDefault(UtilConstantString.CURRENCY),
                    wExpenseSubtype = 0,
                    wExpAmt = 10,
                    wExpenseType = 1,
                    wIsUseBlackCard = 'N',
                    wOrderNo = "CRM121",
                    wReceiptNo = "12121",
                    wRemark = string.Empty,
                    wTotalAmt = 10,
                    wUpdBy = Utils.LoginUsrId,
                    wUpdDt = DateTime.Now
                },
                wSetBookingResult = BookingAllFieldObject()
            };
        }

        public SetBookingResult BookingRequiredFieldObject() {
            SetBookingResult _result = new SetBookingResult();
            _result.wDebitCounterRid = GetServiceCounterId();
            _result.wReqCounterRid = GetServiceCounterId();
            _result.wDebitAgentCodeIn = GetAgentCodeInByAccount("AA1");
            _result.wReqAgentCodeIn = GetAgentCodeInByAccount("NU2112");
            _result.wReqDepartment = GetLookupCodeDefault(UtilConstantString.DEPARTMENT);
            _result.wApprovalAgentCodeIn = "";
            _result.wAssBookerTel = "";
            _result.wAsstBookerEmail = "";
            _result.wAsstBooker = "";
            _result.wCancelReasonCd = "";
            _result.wCrtBy = LoginUsrId;
            _result.wCrtDt = DateTime.Now;
            _result.wDebitCustomerRid = 0;
            _result.wDepositAmt = 0;
            _result.wDeptFollwedCd = "";
            _result.wEventCodeRid = 0;
            _result.wGUID = Guid.NewGuid();
            _result.wOtherReason = "";
            _result.wOwnerAuthTelephone = "";
            _result.wReqCustomerRid = 0;
            _result.wReqUserRid = 0;
            _result.wStaffFollwedRid = 0;
            _result.wStaffTelephone = "";
            _result.wTravePkgRid = 0;
            _result.wUpdDt = DateTime.Now;
            _result.wUpdBy = LoginUsrId;

            return _result;
        }

        public SetBookingResult BookingAllFieldObject() {
            SetBookingResult _result = new SetBookingResult();
            _result.wDebitCounterRid = GetServiceCounterId();
            _result.wReqCounterRid = GetServiceCounterId();
            _result.wDebitAgentCodeIn = GetAgentCodeInByAccount("AA1");
            _result.wReqAgentCodeIn = GetAgentCodeInByAccount("NU2112");
            _result.wReqDepartment = GetLookupCodeDefault(UtilConstantString.DEPARTMENT);
            _result.wApprovalAgentCodeIn = GetAgentCodeInByAccount("AA1");
            _result.wAssBookerTel = "+823-12131313";
            _result.wAsstBookerEmail = "p@p.com";
            _result.wAsstBooker = GetAgentCodeByAccount("AA1");
            _result.wCancelReasonCd = "Test Cancel";
            _result.wCrtBy = LoginUsrId;
            _result.wCrtDt = DateTime.Now;
            _result.wDebitCustomerRid = 0;
            _result.wDepositAmt = 10;

            string wDeptFollwedCd = GetDeptStaffFollwed(_result.wReqAgentCodeIn, true);
            if (!string.IsNullOrEmpty(wDeptFollwedCd))
                _result.wDeptFollwedCd = wDeptFollwedCd;
            else
                _result.wDeptFollwedCd = _result.wReqDepartment;

            _result.wEventCodeRid = GetEventCodeId();
            _result.wGUID = Guid.NewGuid();
            _result.wOtherReason = "Test 001";
            _result.wOwnerAuthTelephone = "+823-12131313";
            _result.wReqCustomerRid = GetOwnerByAccount("NU2112");
            _result.wReqUserRid = GetReqUserId(_result.wReqDepartment);

            string wStaffFollwedRid = GetDeptStaffFollwed(_result.wReqAgentCodeIn, false);
            if (!string.IsNullOrEmpty(wStaffFollwedRid))
                _result.wStaffFollwedRid = Convert.ToInt64(wStaffFollwedRid);
            else
                _result.wStaffFollwedRid = _result.wReqUserRid;


            _result.wStaffTelephone = "+823-12131313";
            _result.wTravePkgRid = GetTravelPackageId();
            _result.wUpdDt = DateTime.Now;
            _result.wUpdBy = LoginUsrId;

            return _result;
        }

        public BookingService.SeteVoucherResult GetBookingVoucherForInsert(long bookingId) {

            var existingVoucher = GetVouchers().First();

            var rt = new SeteVoucherResult();
            rt.wVoucherRid = existingVoucher.RowID;
            rt.wVoucherNo = existingVoucher.wVoucherRefNo.ToString();
            rt.wVoucherType = existingVoucher.wVoucherType;
            rt.wAmount = existingVoucher.wVoucherValue;
            rt.wServiceCounterName = existingVoucher.wCounterCName;
            rt.wServiceCounterRid = existingVoucher.wCounterRID;
            rt.wLineGrp = string.IsNullOrWhiteSpace(existingVoucher.wCorporateCName) ? string.Empty : existingVoucher.wCorporateCName; //CurrentLineGrp;
            rt.wCurrCode = existingVoucher.wVoucherCurrCode;
            rt.wRemark = existingVoucher.wRemark;
            rt.wTicketType = "HELI";
            rt.wSeqNo = 1;
            rt.wStatus = "I";
            rt.wCrtDt = DateTime.Now;
            rt.wCrtBy = Utils.LoginUsrId;
            rt.wUpdBy = Utils.LoginUsrId;
            rt.wUpdDt = DateTime.Now;

            return rt;
        }



        #endregion

        #region Update

        #endregion

        #region Get

        public SetBookingResult GetBookingById(long wBookingRid) {
            var getBooking = BookingClient().GetBooking(new GetBookingRt {
                pBookingId = wBookingRid
            }).wLst.First();

            return new SetBookingResult {
                ExtensionData = getBooking.ExtensionData,
                RowID = getBooking.RowID,
                wAgentCode = getBooking.wReqAgentCodeIn,
                wApprovalAgentCodeIn = getBooking.wApprovalAgentCodeIn,
                wAssBookerTel = getBooking.wAssBookerTel,
                wAsstBooker = getBooking.wAsstBooker,
                wAsstBookerEmail = getBooking.wAsstBookerEmail,
                wBookingType = getBooking.wBookingType,
                wCancelBy = getBooking.wCancelBy,
                wCancelDebitDt = getBooking.wCancelDebitDt,
                wCancelDt = getBooking.wCancelDt,
                wCancelReasonCd = getBooking.wCancelReasonCd,
                wCrtBy = getBooking.wCrtBy,
                wCrtDt = getBooking.wCrtDt,
                wDebitAgentCodeIn = getBooking.wDebitAgentCodeIn,
                wDebitCounterRid = getBooking.wDebitCounterRid,
                wDebitCustomerRid = getBooking.wDebitCustomerRid,
                wDebitDt = getBooking.wDebitDt,
                wDepositAmt = getBooking.wDepositAmt,
                wDeptFollwedCd = getBooking.wDeptFollwedCd,
                wEventCodeRid = getBooking.wEventCodeRid,
                wExpDt = getBooking.wExpDt,
                wGUID = getBooking.wGUID,
                wOtherReason = getBooking.wOtherReason,
                wOwnerAuthTelephone = getBooking.wOwnerAuthTelephone,
                wRefNo = getBooking.wRefNo,
                wReqAgentCodeIn = getBooking.wReqAgentCodeIn,
                wReqCounterRid = getBooking.wReqCounterRid,
                wReqCustomerRid = getBooking.wReqCustomerRid,
                wReqDepartment = getBooking.wReqDepartment,
                wReqUserRid = getBooking.wReqUserRid,
                wStaffFollwedRid = getBooking.wStaffFollwedRid,
                wStaffTelephone = getBooking.wStaffTelephone,
                wTravePkgRid = getBooking.wTravePkgRid,
                wUpdBy = getBooking.wUpdBy,
                wUpdDt = getBooking.wUpdDt
            };
        }

        public AdditionalExpensesResult GetAdditionalExpenseById(long wBookingRid) {
            var getBooking = BookingClient().GetBooking(new GetBookingRt {
                pBookingId = wBookingRid
            }).wLst.First();

            var _rp = BookingClient().GetAdditionalExpensesByBookingId(new GetAdditionalExpensesByBookingIdRt() {
                pwBookingId = wBookingRid,
                bLangCd = UtilConstantString.LangCd_EN_GB,
                bPageNum = 1, bPageSize = 999,
            });

            if (_rp.msg != "OK")
                throw new Exception(_rp.msg);

            if (_rp.wLst == null || _rp.wLst.Count() == 0)
                return null;

            var _additionalExpenseList = _rp.wLst.First();

            var result = new AdditionalExpensesResult {
                bActionType = 'U',

                SetAdditionalExpenses = new SetAdditionalExpensesResult() {
                    ExtensionData = _additionalExpenseList.ExtensionData,
                    PaymentMethodName = _additionalExpenseList.PaymentMethodName,
                    RowID = _additionalExpenseList.RowID,
                    wBookingRefRid = _additionalExpenseList.wBookingRefRid,
                    wBookingRid = _additionalExpenseList.wBookingRid,
                    wBookingStatus = _additionalExpenseList.wBookingStatus,
                    wCost = _additionalExpenseList.wCost,
                    wCrtBy = _additionalExpenseList.wCrtBy,
                    wCrtDt = _additionalExpenseList.wCrtDt,
                    wCurrcode = _additionalExpenseList.wCurrcode,
                    wExpAmt = _additionalExpenseList.wExpAmt,
                    wExpenseSubtype = _additionalExpenseList.wExpenseSubtype,
                    wExpenseSubtypeName = _additionalExpenseList.wExpenseSubtypeName,
                    wExpenseType = _additionalExpenseList.wExpenseType,
                    wExpenseTypeName = _additionalExpenseList.wExpenseTypeName,
                    wIsUseBlackCard = _additionalExpenseList.wIsUseBlackCard,
                    wOrderNo = _additionalExpenseList.wOrderNo,
                    wReceiptNo = _additionalExpenseList.wReceiptNo,
                    wPaymentMethod = _additionalExpenseList.wPaymentMethod,
                    wRemark = _additionalExpenseList.wRemark,
                    wRestaurantRid = _additionalExpenseList.wRestaurantRid,
                    wRoomBookingRid = _additionalExpenseList.wRoomBookingRid,
                    wSeqNo = _additionalExpenseList.wSeqNo,
                    wSpaRid = _additionalExpenseList.wSpaRid,
                    wStatusName = _additionalExpenseList.wStatusName,
                    wTotalAmt = _additionalExpenseList.wTotalAmt,
                    wTravelAgencyRid = _additionalExpenseList.wTravelAgencyRid,
                    wUpdBy = _additionalExpenseList.wUpdBy,
                    wUpdDt = _additionalExpenseList.wUpdDt
                }
            };

            return result;

        }

        public ObservableCollection<SeteVoucherResult> GetVouchers(long bookingId) {
            GeteVoucherRp _rp = BookingClient().GeteVoucher(new GeteVoucherRt() { pwBookingRid = bookingId });

            var voucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;

            if (_rp.msg != "OK")
                throw new Exception(_rp.msg);

            if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                foreach (GeteVoucherResult item in _rp.wLst) {
                    rt = new SeteVoucherResult();
                    rt.RowID = item.RowID;
                    rt.wBookingRid = item.wBookingRid;
                    rt.wVoucherRid = item.wVoucherRid;
                    rt.wVoucherNo = item.wVoucherNo.ToString();
                    rt.wVoucherType = item.wVoucherType;
                    rt.wAmount = item.wAmount;
                    rt.wServiceCounterName = item.wServiceCounterName;
                    rt.wServiceCounterRid = item.wServiceCounterRid;
                    rt.wLineGrp = string.IsNullOrWhiteSpace(item.wLineGrp) ? string.Empty : item.wLineGrp; //item.wLineGrp;
                    rt.wCurrCode = item.wCurrCode;
                    rt.wRemark = item.wRemark;
                    rt.wTicketType = item.wVoucherType;
                    rt.wSeqNo = item.wSeqNo;
                    rt.wStatus = item.wStatus;
                    rt.wCrtDt = item.wCrtDt;
                    rt.wCrtBy = item.wCrtBy;
                    rt.wUpdBy = item.wUpdBy;
                    rt.wUpdDt = item.wUpdDt;

                    voucherLstData.Add(rt);
                }
            }

            return null;

        }

        public GetBookingHeliResult GetHeliBookingItemById(long wBookingRid) {
            return BookingClient().GetBookingHeli(new GetBookingHeliRt {
                pBookingRefRid = wBookingRid
            }).wLst.First();
        }

        #endregion

        #region PRIVATE FUNCTION
        private GetLookUpResult[] GetmLookUp() {
            GetLookUpResult[] _result = null;
            GetLookUpRt _rt = new GetLookUpRt();
            _rt.bLangCd = UtilConstantString.LangCd_EN_GB;
            _rt.pStatus = 'A';
            _rt.bPageNum = 1;
            _rt.bPageSize = int.MaxValue;
            GetLookUpRp _rp = MasterClient().GetLookUp(_rt);

            if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                return _rp.wLst;
            }

            return _result;
        }

        private GetVoucherResult[] GetVouchers() {

            GetVoucherRp _u = ShareClient().GetVoucher(new GetVoucherRt {
                pCounterRID = 0,
                pCorpordateRID = 0,
                pVoucherRefNo = 0,//Convert.ToInt64(string.IsNullOrEmpty(__spvm.wText1) ? "0" : __spvm.wText1),
                pVoucherType = string.Empty,
                pStatus = 'N',
                bPageSize = 100,
                bPageNum = 1,
                bLangCd = UtilConstantString.LangCd_EN_GB,
                pFromVoucherRefNo = 0,
                pToVoucherRefNo = 0
            });

            if (_u.msg == "OK")
                return _u.wLst;

            throw new Exception(_u.msg);
        }


        #endregion

    }
}
