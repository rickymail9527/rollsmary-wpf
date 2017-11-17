using CRM.UnitTest.MasterService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.UnitTest.Master.Airport {
    class GetAirportObject {
        #region Filters
        /// <summary>
        /// Get all records object for airport
        /// </summary>
        /// <returns></returns>
        public static GetAirportRt GetAllRecordsObject() {
            GetAirportRt _rt = new GetAirportRt() {
                pwCode = string.Empty,
                pwName = string.Empty,
                pwCity = string.Empty,
                pwStatus = string.Empty,
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };
            return _rt;
        }

        /// <summary>
        /// Get active records object for airport
        /// </summary>
        /// <returns></returns>
        public static GetAirportRt GetActiveRecordsObject() {
            GetAirportRt _rt = new GetAirportRt() {
                pwCode = string.Empty,
                pwName = string.Empty,
                pwCity = string.Empty,
                pwStatus = "A",
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };
            return _rt;
        }

        /// <summary>
        /// Get terminated records object for airport
        /// </summary>
        /// <returns></returns>
        public static GetAirportRt GetTerminatedRecordsObject() {
            GetAirportRt _rt = new GetAirportRt() {
                pwCode = string.Empty,
                pwName = string.Empty,
                pwCity = string.Empty,
                pwStatus = "T",
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };
            return _rt;
        }

        /// <summary>
        /// Get code records object for airport
        /// </summary>
        /// <returns></returns>
        public static GetAirportRt GetCodeRecordsObject() {
            GetAirportRt _rt = new GetAirportRt() {
                pwCode = "HYD",
                pwName = string.Empty,
                pwCity = string.Empty,
                pwStatus = string.Empty,
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };
            return _rt;
        }

        /// <summary>
        /// Get name records object for airport
        /// </summary>
        /// <returns></returns>
        public static GetAirportRt GetNameRecordsObject() {
            GetAirportRt _rt = new GetAirportRt() {
                pwCode = string.Empty,
                pwName = "Airport",
                pwCity = string.Empty,
                pwStatus = string.Empty,
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };
            return _rt;
        }

        /// <summary>
        /// Get city records object for airport
        /// </summary>
        /// <returns></returns>
        public static GetAirportRt GetCityRecordsObject() {
            GetAirportRt _rt = new GetAirportRt() {
                pwCode = string.Empty,
                pwName = string.Empty,
                pwCity = "LIT",
                pwStatus = string.Empty,
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };
            return _rt;
        }

        /// <summary>
        /// Get all filter records object for airport
        /// </summary>
        /// <returns></returns>
        public static GetAirportRt GetAllFilterRecordsObject() {
            GetAirportRt _rt = new GetAirportRt() {
                pwCode = "HYD",
                pwName = "Airport",
                pwCity = "LIT",
                pwStatus = "A",
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };
            return _rt;
        }
        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get airport object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetAirportRt GetAirportObjectWithAllFields(ActionType type, GetAirportResult result = null) {
            List<SetAirportResult> list = new List<SetAirportResult>();
            SetAirportRt rtn = new SetAirportRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetAirportResult {
                             RowID = 0,
                             wName = Common.RandomString(5),
                             wCode = Common.RandomString(3),
                             wCity = "LIT",
                             wRemark = "Remarks for Airport",
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetAirportResult {
                         RowID = result.RowID,
                         wName = result.wName,
                         wCode = result.wCode,
                         wCity = result.wCityCode,
                         wRemark = result.wRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now
                     });
                    break;

            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get airport object with required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetAirportRt GetAirportObjectWithRequiredFields(ActionType type, GetAirportResult result = null) {
            List<SetAirportResult> list = new List<SetAirportResult>();
            SetAirportRt rtn = new SetAirportRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetAirportResult {
                             RowID = 0,
                             wName = Common.RandomString(5),
                             wCode = Common.RandomString(3),
                             wCity = "LIT",
                             wRemark = string.Empty,
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetAirportResult {
                         RowID = result.RowID,
                         wName = result.wName,
                         wCode = result.wCode,
                         wCity = result.wCityCode,
                         wRemark = result.wRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now
                     });
                    break;

            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get airport object with code exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetAirportRt GetAirportObjectWithCodeExceedingMaxLength(ActionType type, GetAirportResult result = null) {
            List<SetAirportResult> list = new List<SetAirportResult>();
            SetAirportRt rtn = new SetAirportRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetAirportResult {
                             RowID = 0,
                             wName = Common.RandomString(5),
                             wCode = Common.RandomString(50),
                             wCity = "LIT",
                             wRemark = string.Empty,
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now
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
        /// Get airport object with name exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetAirportRt GetAirportObjectWithNameExceedingMaxLength(ActionType type, GetAirportResult result = null) {
            List<SetAirportResult> list = new List<SetAirportResult>();
            SetAirportRt rtn = new SetAirportRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetAirportResult {
                             RowID = 0,
                             wName = Common.RandomString(150),
                             wCode = Common.RandomString(3),
                             wCity = "LIT",
                             wRemark = string.Empty,
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now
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
        /// Get airport object with missing required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetAirportRt GetAirportObjectWithMissingRequiredFields(ActionType type, GetAirportResult result = null) {
            List<SetAirportResult> list = new List<SetAirportResult>();
            SetAirportRt rtn = new SetAirportRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetAirportResult {
                             RowID = 0,
                             //wName = missing,
                             //wCode = missing,
                             wCity = "LIT",
                             wRemark = string.Empty,
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now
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
        /// Get airport object with missing required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetAirportRt GetAirportObjectWithChineseCode(ActionType type, GetAirportResult result = null) {
            List<SetAirportResult> list = new List<SetAirportResult>();
            SetAirportRt rtn = new SetAirportRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetAirportResult {
                             RowID = 0,
                             wName = Common.RandomString(5),
                             wCode = "星際酒店(澳門",
                             wCity = "LIT",
                             wRemark = string.Empty,
                             wSeqNo = 0,
                             wStatus = 'A',
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now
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
