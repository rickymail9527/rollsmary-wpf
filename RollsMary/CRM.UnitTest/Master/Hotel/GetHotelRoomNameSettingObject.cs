using CRM.UnitTest.MasterService;
using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.UnitTest.Master.Hotel {
    class GetHotelRoomNameSettingObject {

        #region Filters
        /// <summary>
        /// Get all records object for HotelRoom
        /// </summary>
        /// <returns></returns>
        public static GetHotelRoomRt GetAllRecordsObject() {
            GetHotelRoomRt _rt = new GetHotelRoomRt() {
                pStatus = ' ',
                bLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get active records object for HotelRoom
        /// </summary>
        /// <returns></returns>
        public static GetHotelRoomRt GetActiveRecordsObject() {
            GetHotelRoomRt _rt = new GetHotelRoomRt() {
                pStatus = 'A',
                bLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get terminated records object for HotelRoom
        /// </summary>
        /// <returns></returns>
        public static GetHotelRoomRt GetTerminatedRecordsObject() {
            GetHotelRoomRt _rt = new GetHotelRoomRt() {
                pStatus = 'T',
                bLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get hotelroom object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRoomRt GetHotelRoomObjectWithAllFields(ActionType type, GetHotelRoomResult result = null) {
            List<SetHotelRoomResult> list = new List<SetHotelRoomResult>();
            SetHotelRoomRt rtn = new SetHotelRoomRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetHotelRoomResult {
                             wHotelRid = 99000000010115,
                             wCode = Common.RandomString(3),
                             wName = Common.RandomString(10),
                             wEname = Common.RandomString(10),
                             wJname = Common.RandomString(10),
                             wThname = Common.RandomString(10),
                             wKname = Common.RandomString(10),
                             wSeqNo = 0,
                             wRemarks = "Remarks",
                             wStatus = 'A',
                             wUpdDt = DateTime.Now,
                             wCrtBy = 1,
                             wUpdBy = 1
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetHotelRoomResult {
                         RowID = result.RowID,
                         wHotelRid = 99000000010115,
                         wCode = result.wCode,
                         wName = result.wName,
                         wEname = result.wEname,
                         wJname = result.wJname,
                         wThname = result.wThname,
                         wKname = result.wKname,
                         wRemarks = result.wRemarks,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdDt = DateTime.Now,
                         wUpdBy = 1
                     });
                    break;

            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get hotelroom object with only required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRoomRt GetHotelRoomObjectWithRequiredFields(ActionType type, GetHotelRoomResult result = null) {
            List<SetHotelRoomResult> list = new List<SetHotelRoomResult>();
            SetHotelRoomRt rtn = new SetHotelRoomRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetHotelRoomResult {
                             wHotelRid = 99000000010115,
                             wCode = Common.RandomString(3),
                             wName = Common.RandomString(10),
                             wEname = Common.RandomString(10),
                             wJname = Common.RandomString(10),
                             wThname = Common.RandomString(10),
                             wKname = Common.RandomString(10),
                             wSeqNo = 0,
                             wStatus = 'A',
                             wRemarks = "Remarks",
                             wUpdDt = DateTime.Now,
                             wCrtDt = DateTime.Now,
                             wCrtBy = 1,
                             wUpdBy = 1
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetHotelRoomResult {
                         RowID = result.RowID,
                         wHotelRid = 99000000010115,
                         wCode = result.wCode,
                         wName = result.wName,
                         wEname = result.wEname,
                         wJname = result.wJname,
                         wThname = result.wThname,
                         wKname = result.wKname,
                         wRemarks = result.wRemarks,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdDt = DateTime.Now,
                         wUpdBy = 1
                     });
                    break;

            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get hotelroom object with some missing required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRoomRt GetHotelRoomObjectWithMissingRequiredFields(ActionType type, GetHotelRoomResult result = null) {
            List<SetHotelRoomResult> list = new List<SetHotelRoomResult>();
            SetHotelRoomRt rtn = new SetHotelRoomRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetHotelRoomResult {
                             wHotelRid = 99000000010115,
                             //wCode = missing
                             wName = Common.RandomString(10),
                             wEname = Common.RandomString(10),
                             wJname = Common.RandomString(10),
                             wThname = Common.RandomString(10),
                             wKname = Common.RandomString(10),
                             wRemarks = "Remarks",
                             wSeqNo = 0,
                             wStatus = 'A',
                             wUpdDt = DateTime.Now,
                             wCrtBy = 1,
                             wUpdBy = 1
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    break;

            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get hotelroom object with code length greater than 30 chars
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRoomRt GetHotelRoomObjectWithCodeExceedingMaxLength(ActionType type, GetHotelRoomResult result = null) {
            List<SetHotelRoomResult> list = new List<SetHotelRoomResult>();
            SetHotelRoomRt rtn = new SetHotelRoomRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                          new SetHotelRoomResult {
                              wHotelRid = 99000000010115,
                              wCode = Common.RandomString(35),
                              wName = Common.RandomString(10),
                              wEname = Common.RandomString(10),
                              wJname = Common.RandomString(10),
                              wThname = Common.RandomString(10),
                              wKname = Common.RandomString(10),
                              wRemarks = "Remarks",
                              wSeqNo = 0,
                              wStatus = 'A',
                              wUpdDt = DateTime.Now,
                              wCrtBy = 1,
                              wUpdBy = 1
                          });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetHotelRoomResult {
                         RowID = result.RowID,
                         wHotelRid = 99000000010115,
                         wCode = result.wCode,
                         wName = result.wName,
                         wEname = result.wEname,
                         wJname = result.wJname,
                         wThname = result.wThname,
                         wKname = result.wKname,
                         wRemarks = result.wRemarks,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdDt = DateTime.Now,
                         wUpdBy = 1
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get hotelroom object with code length greater than 30 chars
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRoomRt GetHotelRoomObjectWithNameExceedingMaxLength(ActionType type, GetHotelRoomResult result = null) {
            List<SetHotelRoomResult> list = new List<SetHotelRoomResult>();
            SetHotelRoomRt rtn = new SetHotelRoomRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                          new SetHotelRoomResult {
                              wHotelRid = 99000000010115,
                              wCode = Common.RandomString(30),
                              wName = Common.RandomString(450),
                              wEname = Common.RandomString(10),
                              wJname = Common.RandomString(10),
                              wThname = Common.RandomString(10),
                              wKname = Common.RandomString(10),
                              wRemarks = "Remarks",
                              wSeqNo = 0,
                              wStatus = 'A',
                              wUpdDt = DateTime.Now,
                              wCrtBy = 1,
                              wUpdBy = 1
                          });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetHotelRoomResult {
                         RowID = result.RowID,
                         wHotelRid = 99000000010115,
                         wCode = result.wCode,
                         wName = result.wName,
                         wEname = result.wEname,
                         wJname = result.wJname,
                         wThname = result.wThname,
                         wKname = result.wKname,
                         wRemarks = result.wRemarks,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdDt = DateTime.Now,
                         wUpdBy = 1
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get hotelroom object with chinese code
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRoomRt GetHotelRoomObjectWithChineseCode(ActionType type, GetHotelRoomResult result = null) {
            List<SetHotelRoomResult> list = new List<SetHotelRoomResult>();
            SetHotelRoomRt rtn = new SetHotelRoomRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetHotelRoomResult {
                             wHotelRid = 99000000010115,
                             wCode = "只依靠下線開工",
                             wName = Common.RandomString(450),
                             wEname = Common.RandomString(10),
                             wJname = Common.RandomString(10),
                             wThname = Common.RandomString(10),
                             wKname = Common.RandomString(10),
                             wRemarks = "Remarks",
                             wSeqNo = 0,
                             wStatus = 'A',
                             wUpdDt = DateTime.Now,
                             wCrtBy = 1,
                             wUpdBy = 1
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetHotelRoomResult {
                         RowID = result.RowID,
                         wHotelRid = 99000000010115,
                         wCode = result.wCode,
                         wName = result.wName,
                         wEname = result.wEname,
                         wJname = result.wJname,
                         wThname = result.wThname,
                         wKname = result.wKname,
                         wRemarks = result.wRemarks,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdDt = DateTime.Now,
                         wUpdBy = 1
                     });
                    break;

            }
            rtn.pLst = list.ToArray();
            return rtn;
        }
        #endregion
    }
}
