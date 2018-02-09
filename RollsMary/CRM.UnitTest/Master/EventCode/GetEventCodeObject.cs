using CRM.UnitTest.MasterService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.UnitTest.Master.EventCode {
    class GetEventCodeObject {
        #region Filters
        /// <summary>
        /// Get all records object for EventCode
        /// </summary>
        /// <returns></returns>
        public static GetEventCodeRt GetAllRecordsObject() {
            GetEventCodeRt _rt = new GetEventCodeRt() {
                pwStatus = ' ',
                pwLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get active records object for EventCode
        /// </summary>
        /// <returns></returns>
        public static GetEventCodeRt GetActiveRecordsObject() {
            GetEventCodeRt _rt = new GetEventCodeRt() {
                pwStatus = 'A',
                pwLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get terminated records object for EventCode
        /// </summary>
        /// <returns></returns>
        public static GetEventCodeRt GetTerminatedRecordsObject() {
            GetEventCodeRt _rt = new GetEventCodeRt() {
                pwStatus = 'T',
                pwLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }
        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get EventCode detail object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetEventCodeRt GetEventCodeDetailObjectWithAllFields(ActionType type, GetEventCodeResult result = null) {
            List<SetEventCodeResult> list = new List<SetEventCodeResult>();
            SetEventCodeRt rtn = new SetEventCodeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetEventCodeResult {
                             RowID = 0,
                             wEventCode = Common.RandomString(5) + Common.RandomString(5)+ Common.RandomString(5),
                             wCName = Common.RandomString(50),
                             wEName = Common.RandomString(50),
                             wRegion = string.Empty,
                             wStartDt = DateTime.Now.Date,
                             wEndDt = DateTime.Now.Date.Date,
                             wRemark = string.Empty,
                             wYear = string.Empty,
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
                     new SetEventCodeResult {
                         RowID = result.RowID,
                         wEventCode = result.wEventCode,
                         wCName = result.wCName,
                         wEName = result.wEName,
                         wRegion = result.wRegion,
                         wStartDt = result.wStartDt,
                         wEndDt = result.wEndDt,
                         wRemark = result.wRemark,
                         wYear = result.wYear,
                         wStatus = 'A',
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get EventCode detail object with required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetEventCodeRt GetEventCodeDetailObjectWithRequiredFields(ActionType type, GetEventCodeResult result = null) {
            List<SetEventCodeResult> list = new List<SetEventCodeResult>();
            SetEventCodeRt rtn = new SetEventCodeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetEventCodeResult {
                             RowID = 0,
                             wEventCode = Common.RandomString(5) + Common.RandomString(5) + Common.RandomString(5),
                             wCName = string.Empty,
                             wEName = string.Empty,
                             wRegion = string.Empty,
                             wStartDt = DateTime.MaxValue,
                             wEndDt = DateTime.MaxValue,
                             wRemark = string.Empty,
                             wYear = string.Empty,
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
                     new SetEventCodeResult {
                         RowID = result.RowID,
                         wEventCode = result.wEventCode,
                         wCName = result.wCName,
                         wEName = result.wEName,
                         wRegion = result.wRegion,
                         wStartDt = result.wStartDt,
                         wEndDt = result.wEndDt,
                         wRemark = result.wRemark,
                         wYear = result.wYear,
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
        /// Get EventCode detail object with Chinese name exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetEventCodeRt GetEventCodeDetailObjectWithCNameExceedingMaxLength(ActionType type, GetEventCodeResult result = null) {
            List<SetEventCodeResult> list = new List<SetEventCodeResult>();
            SetEventCodeRt rtn = new SetEventCodeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetEventCodeResult {
                             RowID = 0,
                             wEventCode = Common.RandomString(5) + Common.RandomString(5) + Common.RandomString(5),
                             wCName = Common.RandomString(600),
                             wEName = Common.RandomString(10),
                             wRegion = Common.RandomString(10),
                             wStartDt = DateTime.Now,
                             wEndDt = DateTime.Now,
                             wRemark = Common.RandomString(10),
                             wYear = Common.RandomString(10),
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
                     new SetEventCodeResult {
                         RowID = result.RowID,
                         wEventCode = result.wEventCode,
                         wCName = result.wCName,
                         wEName = result.wEName,
                         wRegion = result.wRegion,
                         wStartDt = result.wStartDt,
                         wEndDt = result.wEndDt,
                         wRemark = result.wRemark,
                         wYear = result.wYear,
                         wStatus = 'A',
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get EventCode detail object with remark exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetEventCodeRt GetEventCodeDetailObjectWithRemarkExceedingMaxLength(ActionType type, GetEventCodeResult result = null) {
            List<SetEventCodeResult> list = new List<SetEventCodeResult>();
            SetEventCodeRt rtn = new SetEventCodeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetEventCodeResult {
                             RowID = 0,
                             wEventCode = Common.RandomString(5) + Common.RandomString(5) + Common.RandomString(5),
                             wCName = Common.RandomString(10),
                             wEName = Common.RandomString(10),
                             wRegion = Common.RandomString(10),
                             wStartDt = DateTime.Now,
                             wEndDt = DateTime.Now,
                             wRemark = Common.RandomString(700),
                             wYear = Common.RandomString(10),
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
                     new SetEventCodeResult {
                         RowID = result.RowID,
                         wEventCode = result.wEventCode,
                         wCName = result.wCName,
                         wEName = result.wEName,
                         wRegion = result.wRegion,
                         wStartDt = result.wStartDt,
                         wEndDt = result.wEndDt,
                         wRemark = result.wRemark,
                         wYear = result.wYear,
                         wStatus = 'A',
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get EventCode detail object with missing required field
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetEventCodeRt GetEventCodeDetailObjectWithMissingRequiredField(ActionType type, GetEventCodeResult result = null) {
            List<SetEventCodeResult> list = new List<SetEventCodeResult>();
            SetEventCodeRt rtn = new SetEventCodeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetEventCodeResult {
                             RowID = 0,
                             //wEventCode = Common.RandomString(10),
                             wCName = Common.RandomString(10),
                             wEName = Common.RandomString(10),
                             wRegion = Common.RandomString(10),
                             wStartDt = DateTime.Now,
                             wEndDt = DateTime.Now,
                             wRemark = Common.RandomString(700),
                             wYear = Common.RandomString(10),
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
