using CRM.UnitTest.MasterService;
using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.UnitTest.Master.Hotel {
    class GetRoomAllotmentNameObject {

        #region Filters
        /// <summary>
        /// Get all records object for room allotment
        /// </summary>
        /// <returns></returns>
        public static GetRoomAllotmentRt GetAllRecordsObject() {
            GetRoomAllotmentRt _rt = new GetRoomAllotmentRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                pwLangCd = "en-GB",
            };

            return _rt;
        }

        /// <summary>
        /// Get active records object for room allotment
        /// </summary>
        /// <returns></returns>
        public static GetRoomAllotmentRt GetActiveRecordsObject() {
            GetRoomAllotmentRt _rt = new GetRoomAllotmentRt() {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                pwLangCd = "en-GB",
            };

            return _rt;
        }

        /// <summary>
        /// Get terminated records object for room allotment
        /// </summary>
        /// <returns></returns>
        public static GetRoomAllotmentRt GetTerminatedRecordsObject() {
            GetRoomAllotmentRt _rt = new GetRoomAllotmentRt() {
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
        /// Get room allotment object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionRoomAllotRt GetRoomAllotmentNameObjectWithAllFields(ActionType type, GetRoomAllotmentResult result = null) {
            ActionRoomAllotRt rtn = new ActionRoomAllotRt();
            ActionRoomAllotResult actionResult = new ActionRoomAllotResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                        RowID = 0,
                        wCode = Common.RandomString(3),
                        wName = Common.RandomString(10),
                        wRemark = "Remarks",
                        wStatus = 'A',
                        wSeqNo = 0,
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };
                    
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                        RowID = result.RowID,
                        wCode = result.wCode,
                        wName = result.wName,
                        wRemark = result.wRemarks,
                        wStatus = result.wStatus,
                        wSeqNo = result.wSeqNo,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get room allotment object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionRoomAllotRt GetRoomAllotmentNameObjectWithRequiredFields(ActionType type, GetRoomAllotmentResult result = null) {
            ActionRoomAllotRt rtn = new ActionRoomAllotRt();
            ActionRoomAllotResult actionResult = new ActionRoomAllotResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                        RowID = 0,
                        wCode = Common.RandomString(3),
                        wName = Common.RandomString(10),
                        wRemark = string.Empty,
                        wStatus = 'A',
                        wSeqNo = 0,
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                        RowID = result.RowID,
                        wCode = result.wCode,
                        wName = result.wName,
                        wRemark = result.wRemarks,
                        wStatus = result.wStatus,
                        wSeqNo = result.wSeqNo,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get room allotment object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionRoomAllotRt GetRoomAllotmentNameObjectWithMissingRequiredFields(ActionType type, GetRoomAllotmentResult result = null) {
            ActionRoomAllotRt rtn = new ActionRoomAllotRt();
            ActionRoomAllotResult actionResult = new ActionRoomAllotResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                        RowID = 0,
                        //wCode = missing,
                        wName = Common.RandomString(10),
                        wRemark = string.Empty,
                        wStatus = 'A',
                        wSeqNo = 0,
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                        RowID = result.RowID,
                        wCode = result.wCode,
                        wName = result.wName,
                        wRemark = result.wRemarks,
                        wStatus = result.wStatus,
                        wSeqNo = result.wSeqNo,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get room allotment object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionRoomAllotRt GetRoomAllotmentNameObjectWithChineseCode(ActionType type, GetRoomAllotmentResult result = null) {
            ActionRoomAllotRt rtn = new ActionRoomAllotRt();
            ActionRoomAllotResult actionResult = new ActionRoomAllotResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                        RowID = 0,
                        wCode = "只依靠下線開工",
                        wName = Common.RandomString(10),
                        wRemark = string.Empty,
                        wStatus = 'A',
                        wSeqNo = 0,
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                        RowID = result.RowID,
                        wCode = result.wCode,
                        wName = result.wName,
                        wRemark = result.wRemarks,
                        wStatus = result.wStatus,
                        wSeqNo = result.wSeqNo,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get room allotment object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionRoomAllotRt GetRoomAllotmentNameObjectWithCodeExceedingMaxLength(ActionType type, GetRoomAllotmentResult result = null) {
            ActionRoomAllotRt rtn = new ActionRoomAllotRt();
            ActionRoomAllotResult actionResult = new ActionRoomAllotResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                        RowID = 0,
                        wCode = Common.RandomString(35),
                        wName = Common.RandomString(10),
                        wRemark = string.Empty,
                        wStatus = 'A',
                        wSeqNo = 0,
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

        /// <summary>
        /// Get room allotment object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionRoomAllotRt GetRoomAllotmentNameObjectWithNameExceedingMaxLength(ActionType type, GetRoomAllotmentResult result = null) {
            ActionRoomAllotRt rtn = new ActionRoomAllotRt();
            ActionRoomAllotResult actionResult = new ActionRoomAllotResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pRoomAllotmentResult = new SetRoomAllotmentResult() {
                        RowID = 0,
                        wCode = Common.RandomString(3),
                        wName = Common.RandomString(100),
                        wRemark = string.Empty,
                        wStatus = 'A',
                        wSeqNo = 0,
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

        public static GetServiceCounterRt GetServiceCounterObject() {
            GetServiceCounterRt _rt = new GetServiceCounterRt() {
                pDefaultHotelCode =  "",
                pRegion =  "" ,
                pName = "" ,
                pStatus = ' ' ,
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };
            return _rt;
        }

        #endregion
    }
}
