using CRM.UnitTest.BookingService;
using System;
using System.Collections.Generic;
using System.Linq;
using CRM.UnitTest.Helper;
using RollsMary.Share.Global.Constants;

namespace CRM.UnitTest.Booking.Ferry {
    public class GetFerryObject : ServiceBase {

        private static Utils UtilsHelper => new Utils();

        #region Filters
        /// <summary>
        /// Get all records object for Ferry
        /// </summary>
        /// <returns></returns>
        public static GetBookingFerryRt GetAllRecordsObject() {
            GetBookingFerryRt _rt = new GetBookingFerryRt() {
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = UtilConstantString.LangCd_EN_GB,
                pBookingStatus = ""
            };
            return _rt;
        }


        /// <summary>
        /// Get records object by status for Ferry
        /// </summary>
        /// <returns></returns>
        public static GetBookingFerryRt GetStatusRecordsObject(string pStatusCode) {
            GetBookingFerryRt _rt = new GetBookingFerryRt() {
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = UtilConstantString.LangCd_EN_GB,
                pBookingStatus = pStatusCode
            };
            return _rt;
        }

        /// <summary>
        /// Get object by travelpackage Id.
        /// </summary>
        /// <returns></returns>
        internal static GetFerryDetailsByPackageIdRt GetFerryDetailsObjectByPackageId() {
            return new GetFerryDetailsByPackageIdRt {
                pwTravelPackageId = UtilsHelper.GetTravelPackageId()
            };
        }
        #endregion

        #region Insert 

        public static ActionBookingFerryRt GetBookingFerryObjectWithRequiredField(ActionType pActionType, GetBookingFerryResult _result = null) {

            ActionBookingFerryRt _rt = new ActionBookingFerryRt();
            switch (pActionType) {

                case ActionType.INSERT:
                    _rt.pBookingResult = UtilsHelper.BookingRequiredFieldObject();
                    _rt.pBookingResult.wBookingType = RollsMary.Share.Global.Constants.BookingType.FERRY.ToString();
                    _rt.pBookingFerryResult = new GetBookingFerryResult();
                    _rt.pBookingFerryResult.wOrderNo = "F111";
                    _rt.pBookingFerryResult.wDepartDt = DateTime.Now;
                    _rt.pBookingFerryResult.wTotalAmt = 100;
                    _rt.pBookingFerryResult.wExpAmt = 100;
                    _rt.pBookingFerryResult.wCost = 100;
                    _rt.pBookingFerryResult.wStatus = 'A';
                    _rt.pBookingFerryResult.wBookingStatus = "P";
                    _rt.pBookingFerryResult.wWaived = 'N';
                    _rt.pBookingFerryResult.wUseBlackCard = 'N';
                    _rt.pBookingFerryResult.wReceiptNo = "";
                    _rt.pBookingFerryResult.wUnitAmt = 0;
                    _rt.pBookingFerryResult.wRemark = "";
                    _rt.pBookingFerryResult.wCrtBy = Utils.LoginUsrId;
                    _rt.pBookingFerryResult.wCrtDt = DateTime.Now;
                    break;

                case ActionType.UPDATE:
                    _rt.pBookingFerryResult = _result;
                    _rt.pBookingFerryResult.wOrderNo = "F11112";
                    _rt.pBookingFerryResult.wDepartDt = DateTime.Now;
                    _rt.pBookingFerryResult.wTotalAmt = 120;
                    _rt.pBookingFerryResult.wExpAmt = 130;
                    _rt.pBookingFerryResult.wCost = 140;
                    _rt.pBookingFerryResult.wStatus = 'A';
                    _rt.pBookingFerryResult.wBookingStatus = "C";
                    _rt.pBookingFerryResult.wWaived = 'Y';
                    _rt.pBookingFerryResult.wUseBlackCard = 'Y';
                    _rt.pBookingFerryResult.wReceiptNo = "1214";
                    _rt.pBookingFerryResult.wUnitAmt = 100;
                    _rt.pBookingFerryResult.wRemark = "Test Case 1";
                    break;
                case ActionType.DELETE:
                    _rt.pBookingFerryResult = _result;
                    _rt.pBookingFerryResult.wBookingStatus = "DL";
                    _rt.pBookingFerryResult.wStatus = 'T';
                    break;

            }


            _rt.pBookingFerryResult.wUpdBy = Utils.LoginUsrId;
            _rt.pBookingFerryResult.wUpdDt = DateTime.Now;
            _rt.pBookingFerryResult.wPaymentMethod = UtilsHelper.GetLookupCodeDefault(UtilConstantString.PAYMENT_TYPE);
            _rt.pBookingFerryResult.wRouteRid = UtilsHelper.GetRouteIdByVehicleType(UtilConstantString.FERRY);
            _rt.pBookingFerryResult.wTicketType = UtilsHelper.GetLookupCodeDefault(UtilConstantString.FERRY_TICKET_TYPE);
            _rt.pBookingFerryResult.wClassCd = UtilsHelper.GetLookupCodeDefault(UtilConstantString.FERRY_CLASS);
            _rt.pBookingFerryResult.wCurrCode = UtilsHelper.GetLookupCodeDefault(UtilConstantString.CURRENCY);


            return _rt;
        }


        public static ActionBookingFerryRt GetBookingFerryObjectWithAllField(ActionType pActionType, GetBookingFerryResult _result = null) {
            ActionBookingFerryRt _rt = new ActionBookingFerryRt();
            switch (pActionType) {

                case ActionType.INSERT:
                    _rt.pBookingResult = UtilsHelper.BookingAllFieldObject();
                    _rt.pBookingResult.wBookingType = RollsMary.Share.Global.Constants.BookingType.FERRY.ToString();
                    _rt.pBookingFerryResult = new GetBookingFerryResult();
                    _rt.pBookingFerryResult.wOrderNo = "F111";
                    _rt.pBookingFerryResult.wDepartDt = DateTime.Now;
                    _rt.pBookingFerryResult.wTotalAmt = 100;
                    _rt.pBookingFerryResult.wExpAmt = 100;
                    _rt.pBookingFerryResult.wCost = 100;
                    _rt.pBookingFerryResult.wStatus = 'A';
                    _rt.pBookingFerryResult.wBookingStatus = "P";
                    _rt.pBookingFerryResult.wWaived = 'N';
                    _rt.pBookingFerryResult.wUseBlackCard = 'N';
                    _rt.pBookingFerryResult.wReceiptNo = "";
                    _rt.pBookingFerryResult.wUnitAmt = 0;
                    _rt.pBookingFerryResult.wRemark = "";
                    break;

                case ActionType.UPDATE:
                    _rt.pBookingFerryResult = _result;
                    _rt.pBookingFerryResult.wOrderNo = "F11112";
                    _rt.pBookingFerryResult.wDepartDt = DateTime.Now;
                    _rt.pBookingFerryResult.wTotalAmt = 120;
                    _rt.pBookingFerryResult.wExpAmt = 130;
                    _rt.pBookingFerryResult.wCost = 140;
                    _rt.pBookingFerryResult.wStatus = 'A';
                    _rt.pBookingFerryResult.wBookingStatus = "C";
                    _rt.pBookingFerryResult.wWaived = 'Y';
                    _rt.pBookingFerryResult.wUseBlackCard = 'Y';
                    _rt.pBookingFerryResult.wReceiptNo = "1214";
                    _rt.pBookingFerryResult.wUnitAmt = 100;
                    _rt.pBookingFerryResult.wRemark = "Test Case 1";
                    break;
                case ActionType.DELETE:
                    _rt.pBookingFerryResult = _result;
                    _rt.pBookingFerryResult.wBookingStatus = "DL";
                    _rt.pBookingFerryResult.wStatus = 'T';
                    break;

            }

            _rt.pBookingFerryResult.wCrtBy = Utils.LoginUsrId;
            _rt.pBookingFerryResult.wCrtDt = DateTime.Now;
            _rt.pBookingFerryResult.wUpdBy = Utils.LoginUsrId;
            _rt.pBookingFerryResult.wUpdDt = DateTime.Now;
            _rt.pBookingFerryResult.wPaymentMethod = UtilsHelper.GetLookupCodeDefault(UtilConstantString.PAYMENT_TYPE);
            _rt.pBookingFerryResult.wRouteRid = UtilsHelper.GetRouteIdByVehicleType(UtilConstantString.FERRY);
            _rt.pBookingFerryResult.wTicketType = UtilsHelper.GetLookupCodeDefault(UtilConstantString.FERRY_TICKET_TYPE);
            _rt.pBookingFerryResult.wClassCd = UtilsHelper.GetLookupCodeDefault(UtilConstantString.FERRY_CLASS);
            _rt.pBookingFerryResult.wCurrCode = UtilsHelper.GetLookupCodeDefault(UtilConstantString.CURRENCY);
            return _rt;
        }

        #endregion


        #region

        public static ActionBookingFerryRt GetBookingFerryObjectWithVoucher(GetBookingFerryResult _result) {
            ActionBookingFerryRt _rt = new ActionBookingFerryRt();


            return _rt;
        }

        #endregion


        #region Helper

        #endregion


    }
}
