using CRM.UnitTest.BookingService;
using CRM.UnitTest.Helper;
using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Booking.Helli {
    class GetHeliObject {
        static Utils UtilsHelpers => new Utils();

        #region Filters

        internal static GetBookingHeliRt GetAllRecordsObject() {

            return new GetBookingHeliRt {
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = UtilConstantString.LangCd_EN_GB,
                pBookingStatus = ""
            };
        }

        internal static GetBookingHeliRt GetStatusRecordsObject(string statusCode) {

            return new GetBookingHeliRt {
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = UtilConstantString.LangCd_EN_GB,
                pBookingStatus = statusCode
            };
        }

        internal static GetHeliDetailsByPackageIdRt GetHeliObjectByTravelPkgId() {
            return new GetHeliDetailsByPackageIdRt {
                pwTravelPackageId = UtilsHelpers.GetTravelPackageId()
            };
        }

        internal static ActionBookingHeliRt GetHeliObjectById(long bookingRid) {
            var actionBookingHeliRt = new ActionBookingHeliRt();

            actionBookingHeliRt.pBookingHeliResult = UtilsHelpers.GetHeliBookingItemById(bookingRid);
            actionBookingHeliRt.pBookingResult = UtilsHelpers.GetBookingById(bookingRid);

            var passangerInfo = UtilsHelpers.GetPersonInformation(bookingRid, UtilConstantString.HELI);
            var additionalExpense = UtilsHelpers.GetAdditionalExpenseById(bookingRid);
            var vouchers = UtilsHelpers.GetVouchers(bookingRid);

            if (passangerInfo != null)
                actionBookingHeliRt.pPassengerDetailsResult = passangerInfo;

            if (additionalExpense != null)
                actionBookingHeliRt.pAdditionalExpenses = new AdditionalExpensesResult[] { UtilsHelpers.GetAdditionalExpenseById(bookingRid) };

            if (vouchers != null)
                actionBookingHeliRt.pVoucherResult = vouchers.ToArray();

            return actionBookingHeliRt;
        }

        internal static ActionBookingHeliRt GetBookingHeliObjectWithAllField() {
            ActionBookingHeliRt _rt = new ActionBookingHeliRt();

            _rt.pBookingResult = UtilsHelpers.BookingAllFieldObject();
            _rt.pBookingResult.wBookingType = BookingType.HELI.ToString();
            _rt.pBookingHeliResult = new GetBookingHeliResult();

            _rt.pBookingHeliResult.wOrderNo = (new Random()).Next().ToString();
            _rt.pBookingHeliResult.wRouteRid = UtilsHelpers.GetRouteIdByVehicleType("HELI");
            _rt.pBookingHeliResult.wPaymentMethod = "DC";
            _rt.pBookingHeliResult.wDepartDt = DateTime.Now;
            _rt.pBookingHeliResult.wExpAmt = 10;
            _rt.pBookingHeliResult.wTotalAmt = 10;
            _rt.pBookingHeliResult.wBookingLocation = UtilsHelpers.GetLookupCodeDefault("HELICOPTER_BOOKING_LOCATION");
            _rt.pBookingHeliResult.wStatus = 'A';
            _rt.pBookingHeliResult.ExtensionData = null;
            _rt.pBookingHeliResult.wAdditionalExp = 100;
            _rt.pBookingHeliResult.wUseBlackCardFlag = 'A';
            _rt.pBookingHeliResult.wUpdDt = DateTime.Now;
            _rt.pBookingHeliResult.wCrtBy = 1;
            _rt.pBookingHeliResult.wCreatedByCName = string.Empty;
            _rt.pBookingHeliResult.wBookingStatus = "P";
            _rt.pBookingHeliResult.wCost = 10;
            _rt.pBookingHeliResult.wCrtDt = DateTime.Now;
            _rt.pBookingHeliResult.wRemark = string.Empty;
            _rt.pBookingHeliResult.wIsCharteredFlight = 'N';
            _rt.pBookingHeliResult.wUnitAmt = 100;
            _rt.pBookingHeliResult.wQuantity = 100;
            _rt.pBookingHeliResult.wCurrCode = UtilsHelpers.GetLookupCodeDefault(UtilConstantString.CURRENCY);
            _rt.pBookingHeliResult.wReceiptNo = "AlohaTest";


            _rt.pBookingHeliResult.wCrtBy = Utils.LoginUsrId;
            _rt.pBookingHeliResult.wCrtDt = DateTime.Now;
            _rt.pBookingHeliResult.wUpdBy = Utils.LoginUsrId;
            _rt.pBookingHeliResult.wUpdDt = DateTime.Now;
            _rt.pBookingHeliResult.wPaymentMethod = UtilsHelpers.GetLookupCodeDefault(UtilConstantString.PAYMENT_TYPE);
            _rt.pBookingHeliResult.wRouteRid = UtilsHelpers.GetRouteIdByVehicleType(UtilConstantString.HELI);
            _rt.pBookingHeliResult.wCurrCode = UtilsHelpers.GetLookupCodeDefault(UtilConstantString.CURRENCY);
            return _rt;
        }

        #endregion Filters

        #region InsertUpdateDelete

        internal static ActionBookingHeliRt GetBookingHeliObjectWithRequiredField() {

            ActionBookingHeliRt _rt = new ActionBookingHeliRt {
                pBookingResult = UtilsHelpers.BookingRequiredFieldObject(),
                pBookingHeliResult = new GetBookingHeliResult {
                    wOrderNo = (new Random()).Next().ToString(),
                    wRouteRid = UtilsHelpers.GetRouteIdByVehicleType("HELI"),
                    wPaymentMethod = "DC",
                    wDepartDt = DateTime.Now,
                    wExpAmt = 10,
                    wTotalAmt = 10,
                    wBookingLocation = UtilsHelpers.GetLookupCodeDefault("HELICOPTER_BOOKING_LOCATION"),
                    wStatus = 'A',
                    ExtensionData = null,
                    wAdditionalExp = 0,
                    wUseBlackCardFlag = 'A',
                    wUpdDt = DateTime.Now,
                    wCrtBy = 1,
                    wCreatedByCName = string.Empty,
                    wBookingStatus = "P",
                    wCost = 10,
                    wCrtDt = DateTime.Now,
                    wRemark = string.Empty,
                    wIsCharteredFlight = 'N',
                    wUnitAmt = 0,
                    wQuantity = 0,
                    wCurrCode = UtilsHelpers.GetLookupCodeDefault(UtilConstantString.CURRENCY),
                    wReceiptNo = "AlohaTest"
                }
            };

            _rt.pBookingResult.wBookingType = "HELI";
            _rt.pBookingHeliResult.wUpdBy = Utils.LoginUsrId;
            _rt.pBookingHeliResult.wUpdDt = DateTime.Now;
            _rt.pBookingHeliResult.wPaymentMethod = UtilsHelpers.GetLookupCodeDefault(UtilConstantString.PAYMENT_TYPE);
            _rt.pBookingHeliResult.wRouteRid = UtilsHelpers.GetRouteIdByVehicleType(UtilConstantString.HELI);
            _rt.pBookingHeliResult.wCurrCode = UtilsHelpers.GetLookupCodeDefault(UtilConstantString.CURRENCY);

            return _rt;
        }

        internal static long GetDocumentInsertData() {
            return UtilsHelpers.GetDocumentRefId();
        }

        internal static ActionBookingHeliRt GetClientInsertData(ActionBookingHeliRt _rt, long? bookingRid) {
            _rt.pPassengerDetailsResult = new SetPassengerDetailsResult[] {
                new SetPassengerDetailsResult() {
                    wBookingRid=bookingRid.Value,
                    wPassengerBookingStatus="P",
                    wPersonRid=UtilsHelpers.GetPersonByAgentCode(_rt.pBookingResult.wAgentCode),
                    wCrtBy= Utils.LoginUsrId,
                    wCrtDt=DateTime.Now,
                    wUpdBy=Utils.LoginUsrId,
                    wUpdDt=DateTime.Now,
                    wRouteRid=_rt.pBookingHeliResult.wRouteRid,
                    wType="HELI",
                    wAirlineId=string.Empty,
                    wAirTicketBookingRid=0,
                    wAirTicketGroupBookingRid=0,
                    wAmount=0,
                    wApplicationStatus="P",
                    wApplicationType="",
                    wCost=0,
                    ExtensionData=null,
                    wTakeOffDt=DateTime.Now,
                    wCancelDebitDt=DateTime.Now,
                    wCancelDt=DateTime.Now,
                    wExpiryDt=DateTime.Now,
                    wIsWaiting='N',
                    wIsValidDateLessThanSixMnth='N',
                    wOrderNo="12"
                 }
            };

            return _rt;
        }

        #endregion Inserts
    }
}
