using CRM.UnitTest.MasterService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.UnitTest.Master.Hotel {
    class GetRoomSellingPriceAndCostObject {
        #region Filters
        /// <summary>
        /// Get all records object for hotel room pricing
        /// </summary>
        /// <returns></returns>
        public static GetHotelRoomPricingRt GetAllRecordsObject() {
            GetHotelRoomPricingRt _rt = new GetHotelRoomPricingRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                pwLangCd = "en-GB"
            };
            return _rt;
        }

        /// <summary>
        /// Get active records object for hotel room pricing
        /// </summary>
        /// <returns></returns>
        public static GetHotelRoomPricingRt GetActiveRecordsObject() {
            GetHotelRoomPricingRt _rt = new GetHotelRoomPricingRt() {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                pwLangCd = "en-GB"
            };
            return _rt;
        }

        /// <summary>
        /// Get terminated records object for hotel room pricing
        /// </summary>
        /// <returns></returns>
        public static GetHotelRoomPricingRt GetTerminatedRecordsObject() {
            GetHotelRoomPricingRt _rt = new GetHotelRoomPricingRt() {
                pStatus = 'T',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                pwLangCd = "en-GB"
            };

            return _rt;
        }
        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get hotel room pricing object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRoomPricingRt GetRoomSellingPriceAndCostObjectWithAllFields(ActionType type, GetHotelRoomPricingResult result = null) {
            List<SetHotelRoomPricingResult> list = new List<SetHotelRoomPricingResult>();
            SetHotelRoomPricingRt rtn = new SetHotelRoomPricingRt();
           

            switch (type) {

                case ActionType.INSERT:

                    list.Add(
                          new SetHotelRoomPricingResult {
                              RowID = 0,
                              wHotelRoomRid = 0,
                              wCrtBy = 1,
                              wCrtDt = DateTime.Now,
                              wCurrCode = "HKD",
                              wEndDate = DateTime.Now.AddDays(4),
                              wStartDate = DateTime.Now.AddDays(2),
                              wMonBreakfastPrice = 1,
                              wMonRoomCost = 10,
                              wMonRoomPrice = 100,
                              wTueBreakfastPrice = 2,
                              wTueRoomCost = 20,
                              wTueRoomPrice = 200,
                              wWedBreakfastPrice = 3,
                              wWedRoomCost = 30,
                              wWedRoomPrice = 300,
                              wThuBreakfastPrice = 4,
                              wThuRoomCost = 40,
                              wThuRoomPrice = 400,
                              wFriBreakfastPrice = 5,
                              wFriRoomCost = 50,
                              wFriRoomPrice = 500,
                              wSatBreakfastPrice = 6,
                              wSatRoomCost = 60,
                              wSatRoomPrice = 600,
                              wSunBreakfastPrice = 7,
                              wSunRoomCost = 70,
                              wSunRoomPrice = 700,
                              wSeqNo = 0,
                              wUpdBy = 1,
                              wUpdDt = DateTime.Now,
                              wStatus = 'A',
                              wIsSpecialDate = 'Y'
                          });

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                          new SetHotelRoomPricingResult {
                              RowID = result.RowID,
                              wHotelRoomRid = result.wHotelRoomRid,
                              wCurrCode = result.wCurrCode,
                              wEndDate = result.wEndDate,
                              wStartDate = result.wStartDate,
                              wMonBreakfastPrice = result.wMonBreakfastPrice,
                              wMonRoomCost = result.wMonRoomCost,
                              wMonRoomPrice = result.wMonRoomPrice,
                              wTueBreakfastPrice = result.wTueBreakfastPrice,
                              wTueRoomCost = result.wTueRoomCost,
                              wTueRoomPrice = result.wTueRoomPrice,
                              wWedBreakfastPrice = result.wWedBreakfastPrice,
                              wWedRoomCost = result.wWedRoomCost,
                              wWedRoomPrice = result.wWedRoomPrice,
                              wThuBreakfastPrice = result.wThuBreakfastPrice,
                              wThuRoomCost = result.wThuRoomCost,
                              wThuRoomPrice = result.wThuRoomPrice,
                              wFriBreakfastPrice = result.wFriBreakfastPrice,
                              wFriRoomCost = result.wFriRoomCost,
                              wFriRoomPrice = result.wFriRoomPrice,
                              wSatBreakfastPrice = result.wSatBreakfastPrice,
                              wSatRoomCost = result.wSatRoomCost,
                              wSatRoomPrice = result.wSatRoomPrice,
                              wSunBreakfastPrice = result.wSunBreakfastPrice,
                              wSunRoomCost = result.wSunRoomCost,
                              wSunRoomPrice = result.wSunRoomPrice,
                              wSeqNo = result.wSeqNo,
                              wCrtBy = result.wCrtBy,
                              wCrtDt = result.wCrtDt,
                              wUpdBy = 1,
                              wUpdDt = DateTime.Now,
                              wStatus = result.wStatus,
                              wIsSpecialDate = result.wIsSpecialPeriod
                          });

                    break;

            }
            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get hotel room pricing object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRoomPricingRt GetRoomSellingPriceAndCostObjectWithRequiredFields(ActionType type, GetHotelRoomPricingResult result = null) {
            List<SetHotelRoomPricingResult> list = new List<SetHotelRoomPricingResult>();
            SetHotelRoomPricingRt rtn = new SetHotelRoomPricingRt();


            switch (type) {

                case ActionType.INSERT:

                    list.Add(
                          new SetHotelRoomPricingResult {
                              RowID = 0,
                              wHotelRoomRid = 0,
                              wCrtBy = 1,
                              wCrtDt = DateTime.Now,
                              wCurrCode = "HKD",
                              wEndDate = null,
                              wStartDate = DateTime.Now.AddDays(2),
                              wSeqNo = 0,
                              wUpdBy = 1,
                              wUpdDt = DateTime.Now,
                              wStatus = 'A',
                              wIsSpecialDate = 'N'
                          });

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                          new SetHotelRoomPricingResult {
                              RowID = result.RowID,
                              wHotelRoomRid = result.wHotelRoomRid,
                              wCurrCode = result.wCurrCode,
                              wEndDate = result.wEndDate,
                              wStartDate = result.wStartDate,
                              wMonBreakfastPrice = result.wMonBreakfastPrice,
                              wMonRoomCost = result.wMonRoomCost,
                              wMonRoomPrice = result.wMonRoomPrice,
                              wTueBreakfastPrice = result.wTueBreakfastPrice,
                              wTueRoomCost = result.wTueRoomCost,
                              wTueRoomPrice = result.wTueRoomPrice,
                              wWedBreakfastPrice = result.wWedBreakfastPrice,
                              wWedRoomCost = result.wWedRoomCost,
                              wWedRoomPrice = result.wWedRoomPrice,
                              wThuBreakfastPrice = result.wThuBreakfastPrice,
                              wThuRoomCost = result.wThuRoomCost,
                              wThuRoomPrice = result.wThuRoomPrice,
                              wFriBreakfastPrice = result.wFriBreakfastPrice,
                              wFriRoomCost = result.wFriRoomCost,
                              wFriRoomPrice = result.wFriRoomPrice,
                              wSatBreakfastPrice = result.wSatBreakfastPrice,
                              wSatRoomCost = result.wSatRoomCost,
                              wSatRoomPrice = result.wSatRoomPrice,
                              wSunBreakfastPrice = result.wSunBreakfastPrice,
                              wSunRoomCost = result.wSunRoomCost,
                              wSunRoomPrice = result.wSunRoomPrice,
                              wSeqNo = result.wSeqNo,
                              wCrtBy = result.wCrtBy,
                              wCrtDt = result.wCrtDt,
                              wUpdBy = 1,
                              wUpdDt = DateTime.Now,
                              wStatus = result.wStatus,
                              wIsSpecialDate = result.wIsSpecialPeriod
                          });

                    break;

            }
            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get hotel room pricing object with Special period Missing EndDate Field
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRoomPricingRt GetRoomSellingPriceAndCostWithSPMissingEndDateFields(ActionType type, GetHotelRoomPricingResult result = null) {
            List<SetHotelRoomPricingResult> list = new List<SetHotelRoomPricingResult>();
            SetHotelRoomPricingRt rtn = new SetHotelRoomPricingRt();


            switch (type) {

                case ActionType.INSERT:

                    list.Add(
                          new SetHotelRoomPricingResult {
                              RowID = 0,
                              wHotelRoomRid = 0,
                              wCrtBy = 1,
                              wCrtDt = DateTime.Now,
                              wCurrCode = "HKD",
                              wEndDate = null,
                              wStartDate = DateTime.Now.AddDays(2),
                              wSeqNo = 0,
                              wUpdBy = 1,
                              wUpdDt = DateTime.Now,
                              wStatus = 'A',
                              wIsSpecialDate = 'Y'
                          });

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                          new SetHotelRoomPricingResult {
                              RowID = result.RowID,
                              wHotelRoomRid = result.wHotelRoomRid,
                              wCurrCode = result.wCurrCode,
                              wEndDate = result.wEndDate,
                              wStartDate = result.wStartDate,
                              wMonBreakfastPrice = result.wMonBreakfastPrice,
                              wMonRoomCost = result.wMonRoomCost,
                              wMonRoomPrice = result.wMonRoomPrice,
                              wTueBreakfastPrice = result.wTueBreakfastPrice,
                              wTueRoomCost = result.wTueRoomCost,
                              wTueRoomPrice = result.wTueRoomPrice,
                              wWedBreakfastPrice = result.wWedBreakfastPrice,
                              wWedRoomCost = result.wWedRoomCost,
                              wWedRoomPrice = result.wWedRoomPrice,
                              wThuBreakfastPrice = result.wThuBreakfastPrice,
                              wThuRoomCost = result.wThuRoomCost,
                              wThuRoomPrice = result.wThuRoomPrice,
                              wFriBreakfastPrice = result.wFriBreakfastPrice,
                              wFriRoomCost = result.wFriRoomCost,
                              wFriRoomPrice = result.wFriRoomPrice,
                              wSatBreakfastPrice = result.wSatBreakfastPrice,
                              wSatRoomCost = result.wSatRoomCost,
                              wSatRoomPrice = result.wSatRoomPrice,
                              wSunBreakfastPrice = result.wSunBreakfastPrice,
                              wSunRoomCost = result.wSunRoomCost,
                              wSunRoomPrice = result.wSunRoomPrice,
                              wSeqNo = result.wSeqNo,
                              wCrtBy = result.wCrtBy,
                              wCrtDt = result.wCrtDt,
                              wUpdBy = 1,
                              wUpdDt = DateTime.Now,
                              wStatus = result.wStatus,
                              wIsSpecialDate = result.wIsSpecialPeriod
                          });

                    break;

            }
            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get hotel room pricing object with no special period
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRoomPricingRt GetRoomSellingPriceAndCostObjectWithNoSpecialPeriod(ActionType type, GetHotelRoomPricingResult result = null) {
            List<SetHotelRoomPricingResult> list = new List<SetHotelRoomPricingResult>();
            SetHotelRoomPricingRt rtn = new SetHotelRoomPricingRt();


            switch (type) {

                case ActionType.INSERT:

                    list.Add(
                          new SetHotelRoomPricingResult {
                              RowID = 0,
                              wHotelRoomRid = 0,
                              wCrtBy = 1,
                              wCrtDt = DateTime.Now,
                              wCurrCode = "HKD",
                              wEndDate = null,
                              wStartDate = DateTime.Now.AddDays(2),
                              wMonBreakfastPrice = 1,
                              wMonRoomCost = 10,
                              wMonRoomPrice = 100,
                              wTueBreakfastPrice = 2,
                              wTueRoomCost = 20,
                              wTueRoomPrice = 200,
                              wWedBreakfastPrice = 3,
                              wWedRoomCost = 30,
                              wWedRoomPrice = 300,
                              wThuBreakfastPrice = 4,
                              wThuRoomCost = 40,
                              wThuRoomPrice = 400,
                              wFriBreakfastPrice = 5,
                              wFriRoomCost = 50,
                              wFriRoomPrice = 500,
                              wSatBreakfastPrice = 6,
                              wSatRoomCost = 60,
                              wSatRoomPrice = 600,
                              wSunBreakfastPrice = 7,
                              wSunRoomCost = 70,
                              wSunRoomPrice = 700,
                              wSeqNo = 0,
                              wUpdBy = 1,
                              wUpdDt = DateTime.Now,
                              wStatus = 'A',
                              wIsSpecialDate = 'N'
                          });

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                          new SetHotelRoomPricingResult {
                              RowID = result.RowID,
                              wHotelRoomRid = result.wHotelRoomRid,
                              wCurrCode = result.wCurrCode,
                              wEndDate = result.wEndDate,
                              wStartDate = result.wStartDate,
                              wMonBreakfastPrice = result.wMonBreakfastPrice,
                              wMonRoomCost = result.wMonRoomCost,
                              wMonRoomPrice = result.wMonRoomPrice,
                              wTueBreakfastPrice = result.wTueBreakfastPrice,
                              wTueRoomCost = result.wTueRoomCost,
                              wTueRoomPrice = result.wTueRoomPrice,
                              wWedBreakfastPrice = result.wWedBreakfastPrice,
                              wWedRoomCost = result.wWedRoomCost,
                              wWedRoomPrice = result.wWedRoomPrice,
                              wThuBreakfastPrice = result.wThuBreakfastPrice,
                              wThuRoomCost = result.wThuRoomCost,
                              wThuRoomPrice = result.wThuRoomPrice,
                              wFriBreakfastPrice = result.wFriBreakfastPrice,
                              wFriRoomCost = result.wFriRoomCost,
                              wFriRoomPrice = result.wFriRoomPrice,
                              wSatBreakfastPrice = result.wSatBreakfastPrice,
                              wSatRoomCost = result.wSatRoomCost,
                              wSatRoomPrice = result.wSatRoomPrice,
                              wSunBreakfastPrice = result.wSunBreakfastPrice,
                              wSunRoomCost = result.wSunRoomCost,
                              wSunRoomPrice = result.wSunRoomPrice,
                              wSeqNo = result.wSeqNo,
                              wCrtBy = result.wCrtBy,
                              wCrtDt = result.wCrtDt,
                              wUpdBy = 1,
                              wUpdDt = DateTime.Now,
                              wStatus = result.wStatus,
                              wIsSpecialDate = result.wIsSpecialPeriod
                          });

                    break;

            }
            rtn.pLst = list.ToArray();
            return rtn;
        }
        #endregion
    }
}
