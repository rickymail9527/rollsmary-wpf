using CRM.UnitTest.MasterService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.UnitTest.Master.Spa {
    class GetSpaSettingsObject {
        #region Filters
        /// <summary>
        /// Get all records object for spa
        /// </summary>
        /// <returns></returns>
        public static GetSpaDetailRt GetAllRecordsObject() {
            GetSpaDetailRt _rt = new GetSpaDetailRt() {
                pwStatus = string.Empty,
                pwLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get active records object for spa
        /// </summary>
        /// <returns></returns>
        public static GetSpaDetailRt GetActiveRecordsObject() {
            GetSpaDetailRt _rt = new GetSpaDetailRt() {
                pwStatus = "A",
                pwLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get terminated records object for spa
        /// </summary>
        /// <returns></returns>
        public static GetSpaDetailRt GetTerminatedRecordsObject() {
            GetSpaDetailRt _rt = new GetSpaDetailRt() {
                pwStatus = "T",
                pwLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }
        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get spa detail object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetSpaDetailRt GetSpaDetailObjectWithAllFields(ActionType type, GetSpaDetailResult result = null) {
            List<SetSpaDetailResult> list = new List<SetSpaDetailResult>();
            SetSpaDetailRt rtn = new SetSpaDetailRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetSpaDetailResult {
                             RowID = 0,
                             wName = Common.RandomString(5),
                           //  wPhone = 9999999999,
                             wHotelRid = 0,
                             wAddress = Common.RandomString(50),
                             wWorkHours = "11:00AM - 09:00PM",
                             wRemark = Common.RandomString(100),
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetSpaDetailResult {
                         RowID = result.RowID,
                         wName = result.wName,
                         wPhone = result.wPhone,
                         wHotelRid = result.wHotelRid,
                         wAddress = result.wAddress,
                         wWorkHours = result.wWorkHours,
                         wRemark = result.wRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get spa detail object with required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetSpaDetailRt GetSpaDetailObjectWithRequiredFields(ActionType type, GetSpaDetailResult result = null) {
            List<SetSpaDetailResult> list = new List<SetSpaDetailResult>();
            SetSpaDetailRt rtn = new SetSpaDetailRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetSpaDetailResult {
                             RowID = 0,
                             wName = Common.RandomString(5),
                             wPhone = "0",
                             wHotelRid = 0,
                             wAddress = string.Empty,
                             wWorkHours = string.Empty,
                             wRemark = string.Empty,
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetSpaDetailResult {
                         RowID = result.RowID,
                         wName = result.wName,
                         wPhone = result.wPhone,
                         wHotelRid = result.wHotelRid,
                         wAddress = result.wAddress,
                         wWorkHours = result.wWorkHours,
                         wRemark = result.wRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get spa detail object with name exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetSpaDetailRt GetSpaDetailObjectWithNameExceedingMaxLength(ActionType type, GetSpaDetailResult result = null) {
            List<SetSpaDetailResult> list = new List<SetSpaDetailResult>();
            SetSpaDetailRt rtn = new SetSpaDetailRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetSpaDetailResult {
                             RowID = 0,
                             wName = Common.RandomString(200),
                             wPhone = "9999999999",
                             wHotelRid = 0,
                             wAddress = Common.RandomString(50),
                             wWorkHours = "11:00AM - 09:00PM",
                             wRemark = Common.RandomString(100),
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetSpaDetailResult {
                         RowID = result.RowID,
                         wName = result.wName,
                         wPhone = result.wPhone,
                         wHotelRid = result.wHotelRid,
                         wAddress = result.wAddress,
                         wWorkHours = result.wWorkHours,
                         wRemark = result.wRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get spa detail object with address exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetSpaDetailRt GetSpaDetailObjectWithAddressExceedingMaxLength(ActionType type, GetSpaDetailResult result = null) {
            List<SetSpaDetailResult> list = new List<SetSpaDetailResult>();
            SetSpaDetailRt rtn = new SetSpaDetailRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetSpaDetailResult {
                             RowID = 0,
                             wName = Common.RandomString(10),
                             wPhone = "9999999999",
                             wHotelRid = 0,
                             wAddress = Common.RandomString(500),
                             wWorkHours = "11:00AM - 09:00PM",
                             wRemark = Common.RandomString(100),
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetSpaDetailResult {
                         RowID = result.RowID,
                         wName = result.wName,
                         wPhone = result.wPhone,
                         wHotelRid = result.wHotelRid,
                         wAddress = result.wAddress,
                         wWorkHours = result.wWorkHours,
                         wRemark = result.wRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get spa detail object with workhours exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetSpaDetailRt GetSpaDetailObjectWithWorkHoursExceedingMaxLength(ActionType type, GetSpaDetailResult result = null) {
            List<SetSpaDetailResult> list = new List<SetSpaDetailResult>();
            SetSpaDetailRt rtn = new SetSpaDetailRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetSpaDetailResult {
                             RowID = 0,
                             wName = Common.RandomString(10),
                             wPhone = "9999999999",
                             wHotelRid = 0,
                             wAddress = Common.RandomString(100),
                             wWorkHours = Common.RandomString(500),
                             wRemark = Common.RandomString(100),
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetSpaDetailResult {
                         RowID = result.RowID,
                         wName = result.wName,
                         wPhone = result.wPhone,
                         wHotelRid = result.wHotelRid,
                         wAddress = result.wAddress,
                         wWorkHours = result.wWorkHours,
                         wRemark = result.wRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get spa detail object with remark exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetSpaDetailRt GetSpaDetailObjectWithRemarkExceedingMaxLength(ActionType type, GetSpaDetailResult result = null) {
            List<SetSpaDetailResult> list = new List<SetSpaDetailResult>();
            SetSpaDetailRt rtn = new SetSpaDetailRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetSpaDetailResult {
                             RowID = 0,
                             wName = Common.RandomString(10),
                             wPhone = "999999999",
                             wHotelRid = 0,
                             wAddress = Common.RandomString(100),
                             wWorkHours = Common.RandomString(100),
                             wRemark = Common.RandomString(600),
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetSpaDetailResult {
                         RowID = result.RowID,
                         wName = result.wName,
                         wPhone = result.wPhone,
                         wHotelRid = result.wHotelRid,
                         wAddress = result.wAddress,
                         wWorkHours = result.wWorkHours,
                         wRemark = result.wRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get spa detail object with missing required field
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetSpaDetailRt GetSpaDetailObjectWithMissingRequiredField(ActionType type, GetSpaDetailResult result = null) {
            List<SetSpaDetailResult> list = new List<SetSpaDetailResult>();
            SetSpaDetailRt rtn = new SetSpaDetailRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetSpaDetailResult {
                             RowID = 0,
                             //wName = Common.RandomString(10),missing
                             wPhone = "5555555555",
                             wHotelRid = 0,
                             wAddress = Common.RandomString(100),
                             wWorkHours = Common.RandomString(100),
                             wRemark = Common.RandomString(600),
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }
        #endregion
    }
}
