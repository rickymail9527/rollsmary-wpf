using CRM.UnitTest.MasterService;
using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace CRM.UnitTest.Master.Hotel {
    class GetRoomAllotmentQuantityObject {
        #region Filters
        /// <summary>
        /// Get all records object for room allotment quantity
        /// </summary>
        /// <returns></returns>
        public static GetAllotmentHotelRt GetAllRecordsObject() {
            GetAllotmentHotelRt _rt = new GetAllotmentHotelRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                pwLangCd = "en-GB",
            };

            return _rt;
        }

        /// <summary>
        /// Get active records object for room allotment quantity
        /// </summary>
        /// <returns></returns>
        public static GetAllotmentHotelRt GetActiveRecordsObject() {
            GetAllotmentHotelRt _rt = new GetAllotmentHotelRt() {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                pwLangCd = "en-GB",
            };

            return _rt;
        }

        /// <summary>
        /// Get terminated records object for room allotment quantity
        /// </summary>
        /// <returns></returns>
        public static GetAllotmentHotelRt GetTerminatedRecordsObject() {
            GetAllotmentHotelRt _rt = new GetAllotmentHotelRt() {
                pStatus = 'T',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                pwLangCd = "en-GB",
            };

            return _rt;
        }
        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get room allotment quantity object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionAllotmentHotelRt GetRoomAllotmentQuantityObjectWithAllFields(ActionType type, GetAllotmentHotelResult result = null) {
            ActionAllotmentHotelRt rtn = new ActionAllotmentHotelRt();
            ActionAllotHotelResult actionResult = new ActionAllotHotelResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                        RowID = 0,
                        wHotelRid = 0,
                        wRoomRid = 0,
                        wIsSpecialDate = 'Y',
                        wStartDate = DateTime.Now.Date.AddDays(2),
                        wEndDate = DateTime.Now.Date.AddDays(4),
                        wSeqNo = 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                        RowID = result.RowID,
                        wHotelRid = result.wHotelRid,
                        wRoomRid = result.wRoomRid,
                        wIsSpecialDate = result.wIsSpecialDate,
                        wStartDate = result.wStartDate,
                        wEndDate = result.wEndDate,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get room allotment quantity object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionAllotmentHotelRt GetRoomAllotmentQuantityObjectWithRequiredFields(ActionType type, GetAllotmentHotelResult result = null) {
            ActionAllotmentHotelRt rtn = new ActionAllotmentHotelRt();
            ActionAllotHotelResult actionResult = new ActionAllotHotelResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                        RowID = 0,
                        wHotelRid = 0,
                        wRoomRid = 0,
                        wIsSpecialDate = 'Y',
                        wStartDate = DateTime.Now.Date.AddDays(2),
                        wEndDate = DateTime.Now.Date.AddDays(4),
                        wSeqNo = 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                        RowID = result.RowID,
                        wHotelRid = result.wHotelRid,
                        wRoomRid = result.wRoomRid,
                        wIsSpecialDate = result.wIsSpecialDate,
                        wStartDate = result.wStartDate,
                        wEndDate = result.wEndDate,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get room allotment quantity object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionAllotmentHotelRt GetRoomAllotmentQuantityObjectWithNoSpecialPeriod(ActionType type, GetAllotmentHotelResult result = null) {
            ActionAllotmentHotelRt rtn = new ActionAllotmentHotelRt();
            ActionAllotHotelResult actionResult = new ActionAllotHotelResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                        RowID = 0,
                        wHotelRid = 0,
                        wRoomRid = 0,
                        wIsSpecialDate = 'N',
                        wStartDate = DateTime.Now.Date.AddDays(2),
                        wEndDate = null,
                        wSeqNo = 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                        RowID = result.RowID,
                        wHotelRid = result.wHotelRid,
                        wRoomRid = result.wRoomRid,
                        wIsSpecialDate = result.wIsSpecialDate,
                        wStartDate = result.wStartDate,
                        wEndDate = result.wEndDate,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get room allotment quantity object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionAllotmentHotelRt GetRoomAllotmentQuantityObjectWithSameStartEndDate(ActionType type, GetAllotmentHotelResult result = null) {
            ActionAllotmentHotelRt rtn = new ActionAllotmentHotelRt();
            ActionAllotHotelResult actionResult = new ActionAllotHotelResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                        RowID = 0,
                        wHotelRid = 0,
                        wRoomRid = 0,
                        wIsSpecialDate = 'Y',
                        wStartDate = DateTime.Now.Date.AddDays(2),
                        wEndDate = DateTime.Now.Date.AddDays(2),
                        wSeqNo = 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                        RowID = result.RowID,
                        wHotelRid = result.wHotelRid,
                        wRoomRid = result.wRoomRid,
                        wIsSpecialDate = result.wIsSpecialDate,
                        wStartDate = result.wStartDate,
                        wEndDate = result.wEndDate,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get room allotment quantity object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionAllotmentHotelRt GetRoomAllotmentQuantityObjectWithMissingRequiredFields(ActionType type, GetAllotmentHotelResult result = null) {
            ActionAllotmentHotelRt rtn = new ActionAllotmentHotelRt();
            ActionAllotHotelResult actionResult = new ActionAllotHotelResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                        RowID = 0,
                        wHotelRid = 0,
                        wRoomRid = 0,
                        wIsSpecialDate = 'Y',
                        wStartDate = DateTime.Now.Date.AddDays(2),
                        wEndDate = DateTime.Now.Date.AddDays(4),
                        wSeqNo = 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }
        #endregion
    }
}
