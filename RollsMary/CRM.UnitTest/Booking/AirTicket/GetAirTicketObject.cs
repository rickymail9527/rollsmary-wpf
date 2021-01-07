using CRM.UnitTest.BookingService;
using CRM.UnitTest.Helper;
using RollsMary.Share.Global.Constants;
using System;

namespace CRM.UnitTest.Booking.AirTicket {
    public class GetAirTicketObject {

        static Utils UtilsHelpers => new Utils();

        #region Filters

        internal static GetBookingAirTicketLstRt GetAllRecordsObject() {
            return new GetBookingAirTicketLstRt {
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = UtilConstantString.LangCd_EN_GB,
                pBookingStatus = ""
            };
        }

        internal static GetBookingAirTicketLstRt GetStatusRecordsObject(string statusCode) {
            return new GetBookingAirTicketLstRt {
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = UtilConstantString.LangCd_EN_GB,
                pBookingStatus = statusCode
            };
        }

        internal static GetAirTicketDetailsByPackageIdRt GetAirTicketObjectByTravelPkgId() {
            return new GetAirTicketDetailsByPackageIdRt {
                pwTravelPackageId = UtilsHelpers.GetTravelPackageId()
            };
        }

        internal static GetAirTicketDetailsByOrderNoRt GetAirTicketObjectByOrderNo(string orderNo) {
            return new GetAirTicketDetailsByOrderNoRt {
                pOrderNo = orderNo
            };
        }

        internal static GetBookingAirTicketRt GetAirTicketObjectByBookingId(long bookingId) {
            return new GetBookingAirTicketRt {
                pBookingRid= bookingId
            };
        }

        #endregion

        #region InsertUpdateDelete


        internal static ActionBookingAirTicketRt GetBookingAirTicketObjectWithRequiredField(ActionType pActionType, GetBookingAirTicketResult _result = null) {

            ActionBookingAirTicketRt _rt = new ActionBookingAirTicketRt();

            switch (pActionType) {
                case ActionType.INSERT:
                    _rt = new ActionBookingAirTicketRt {
                        pBookingResult = UtilsHelpers.BookingRequiredFieldObject(),
                        pBookingAirTicketResult = new GetBookingAirTicketResult {
                            wOrderNo = (new Random()).Next().ToString(),
                            wPaymentMethod = "DC",
                            wExpAmt = 10,
                            wTotalAmt = 10,
                            wStatus = 'A',
                            ExtensionData = null,
                            wAdditionalExp = 0,
                            wUpdDt = DateTime.Now,
                            wCrtBy = 1,
                            wCreatedByCName = string.Empty,
                            wBookingStatus = "P",
                            wCrtDt = DateTime.Now,
                            wRemark = string.Empty,
                            wQuantity = 0,
                            wCurrCode = UtilsHelpers.GetLookupCodeDefault(UtilConstantString.CURRENCY),
                            wReceiptNo = "AlohaTest"
                        }
                    };
                    _rt.pBookingResult.wBookingType = BookingType.AIRTICKET.ToString();
                    break;
                case ActionType.UPDATE:
                    _rt.pBookingAirTicketResult = _result;
                    _rt.pBookingAirTicketResult.wOrderNo = "F11112";
                    _rt.pBookingAirTicketResult.wTotalAmt = 120;
                    _rt.pBookingAirTicketResult.wExpAmt = 130;
                    _rt.pBookingAirTicketResult.wStatus = 'A';
                    _rt.pBookingAirTicketResult.wBookingStatus = "C";
                    _rt.pBookingAirTicketResult.wReceiptNo = "1214";
                    _rt.pBookingAirTicketResult.wRemark = "Test Case 1";
                    break;
                case ActionType.DELETE:
                    _rt.pBookingAirTicketResult = _result;
                    _rt.pBookingAirTicketResult.wBookingStatus = "DL";
                    _rt.pBookingAirTicketResult.wStatus = 'T';
                    break;
                default:
                    break;
            }

            _rt.pBookingAirTicketResult.wUpdBy = Utils.LoginUsrId;
            _rt.pBookingAirTicketResult.wUpdDt = DateTime.Now;
            _rt.pBookingAirTicketResult.wPaymentMethod = UtilsHelpers.GetLookupCodeDefault(UtilConstantString.PAYMENT_TYPE);
            _rt.pBookingAirTicketResult.wCurrCode = UtilsHelpers.GetLookupCodeDefault(UtilConstantString.CURRENCY);
            
            return _rt;
        }

        #endregion InsertUpdateDelete
    }
}
