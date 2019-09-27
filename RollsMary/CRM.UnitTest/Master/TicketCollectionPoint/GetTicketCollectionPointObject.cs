using CRM.UnitTest.MasterService;
using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace CRM.UnitTest.Master.TicketCollectionPoint {
    class GetTicketCollectionPointObject {
        #region Filters
        /// <summary>
        /// Get all records object for TicketCollectionPoint
        /// </summary>
        /// <returns></returns>
        public static GetTicketCollectionPointRt GetAllRecordsObject() {
            GetTicketCollectionPointRt _rt = new GetTicketCollectionPointRt() {
                pwCode = string.Empty,
                pName = string.Empty,
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = "en-GB"
            };
            return _rt;
        }

        /// <summary>
        /// Get active records object for TicketCollectionPoint
        /// </summary>
        /// <returns></returns>
        public static GetTicketCollectionPointRt GetActiveRecordsObject() {
            GetTicketCollectionPointRt _rt = new GetTicketCollectionPointRt() {
                pwCode = string.Empty,
                pName = string.Empty,
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = "en-GB"
            };
            return _rt;
        }

        /// <summary>
        /// Get terminated records object for TicketCollectionPoint
        /// </summary>
        /// <returns></returns>
        public static GetTicketCollectionPointRt GetTerminatedRecordsObject() {
            GetTicketCollectionPointRt _rt = new GetTicketCollectionPointRt() {
                pwCode = string.Empty,
                pName = string.Empty,
                pStatus = 'T',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = "en-GB"
            };
            return _rt;
        }

        /// <summary>
        /// Get code records object for TicketCollectionPoint
        /// </summary>
        /// <returns></returns>
        public static GetTicketCollectionPointRt GetCodeRecordsObject() {
            GetTicketCollectionPointRt _rt = new GetTicketCollectionPointRt() {
                pwCode = "Al",
                pName = string.Empty,
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = "en-GB"
            };
            return _rt;
        }

        /// <summary>
        /// Get name records object for TicketCollectionPoint
        /// </summary>
        /// <returns></returns>
        public static GetTicketCollectionPointRt GetNameRecordsObject() {
            GetTicketCollectionPointRt _rt = new GetTicketCollectionPointRt() {
                pwCode = string.Empty,
                pName = "Aloha Test",
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = "en-GB"
            };
            return _rt;
        }

        /// <summary>
        /// Get name records object for TicketCollectionPoint
        /// </summary>
        /// <returns></returns>
        public static GetTicketCollectionPointRt GetAllFilterRecordsObject() {
            GetTicketCollectionPointRt _rt = new GetTicketCollectionPointRt() {
                pwCode = "Al",
                pName = "Aloha Test",
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = "en-GB"
            };
            return _rt;
        }
        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get TicketCollectionPoint object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetTicketCollectionPointRt GetTicketCollectionPointObjectWithAllFields(ActionType type, GetTicketCollectionPointResult result = null) {
            List<SetTicketCollectionPointResult> list = new List<SetTicketCollectionPointResult>();
            SetTicketCollectionPointRt rtn = new SetTicketCollectionPointRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetTicketCollectionPointResult {
                             RowID = 0,
                             wCode = Common.RandomString(5),
                             wName = Common.RandomString(10),
                             wIsFerryTic = 'Y' ,
                             wIsAirTic = 'Y' ,
                             wIsCheckInService = 'Y' ,
                             wIsShowTic = 'Y' ,
                             wIsVisa = 'Y' ,
                             wSeqNo = 0,
                             wStatus = 'A',
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetTicketCollectionPointResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wIsFerryTic = result.wHasFerryTic,
                         wIsAirTic = result.wHasAirTic,
                         wIsCheckInService = result.wHasCheckInService,
                         wIsShowTic = result.wHasShowTic,
                         wIsVisa = result.wHasVisa,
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
        /// Get TicketCollectionPoint object with required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetTicketCollectionPointRt GetTicketCollectionPointObjectWithRequiredFields(ActionType type, GetTicketCollectionPointResult result = null) {
            List<SetTicketCollectionPointResult> list = new List<SetTicketCollectionPointResult>();
            SetTicketCollectionPointRt rtn = new SetTicketCollectionPointRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetTicketCollectionPointResult {
                             RowID = 0,
                             wCode = Common.RandomString(5),
                             wName = Common.RandomString(10),
                             wIsFerryTic = 'N',
                             wIsAirTic = 'N',
                             wIsCheckInService = 'N',
                             wIsShowTic = 'N',
                             wIsVisa = 'N',
                             wSeqNo = 0,
                             wStatus = 'A',
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetTicketCollectionPointResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wIsFerryTic = result.wHasFerryTic,
                         wIsAirTic = result.wHasAirTic,
                         wIsCheckInService = result.wHasCheckInService,
                         wIsShowTic = result.wHasShowTic,
                         wIsVisa = result.wHasVisa,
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
        /// Get TicketCollectionPoint object with missing required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetTicketCollectionPointRt GetTicketCollectionPointObjectWithMissingRequiredFields(ActionType type, GetTicketCollectionPointResult result = null) {
            List<SetTicketCollectionPointResult> list = new List<SetTicketCollectionPointResult>();
            SetTicketCollectionPointRt rtn = new SetTicketCollectionPointRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetTicketCollectionPointResult {
                             RowID = 0,
                             //missing
                             //wCode = Common.RandomString(5),
                             //wName = Common.RandomString(10),
                             wIsFerryTic = 'N',
                             wIsAirTic = 'N',
                             wIsCheckInService = 'N',
                             wIsShowTic = 'N',
                             wIsVisa = 'N',
                             wSeqNo = 0,
                             wStatus = 'A',
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now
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
        /// Get TicketCollectionPoint object with code exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetTicketCollectionPointRt GetTicketCollectionPointObjectWithCodeExceedingMaxLength(ActionType type, GetTicketCollectionPointResult result = null) {
            List<SetTicketCollectionPointResult> list = new List<SetTicketCollectionPointResult>();
            SetTicketCollectionPointRt rtn = new SetTicketCollectionPointRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetTicketCollectionPointResult {
                             RowID = 0,
                             wCode = Common.RandomString(100),
                             wName = Common.RandomString(10),
                             wIsFerryTic = 'Y',
                             wIsAirTic = 'Y',
                             wIsCheckInService = 'Y',
                             wIsShowTic = 'Y',
                             wIsVisa = 'Y',
                             wSeqNo = 0,
                             wStatus = 'A',
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetTicketCollectionPointResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wIsFerryTic = result.wHasFerryTic,
                         wIsAirTic = result.wHasAirTic,
                         wIsCheckInService = result.wHasCheckInService,
                         wIsShowTic = result.wHasShowTic,
                         wIsVisa = result.wHasVisa,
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
        /// Get TicketCollectionPoint object with name exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetTicketCollectionPointRt GetTicketCollectionPointObjectWithNameExceedingMaxLength(ActionType type, GetTicketCollectionPointResult result = null) {
            List<SetTicketCollectionPointResult> list = new List<SetTicketCollectionPointResult>();
            SetTicketCollectionPointRt rtn = new SetTicketCollectionPointRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetTicketCollectionPointResult {
                             RowID = 0,
                             wCode = Common.RandomString(10),
                             wName = Common.RandomString(100),
                             wIsFerryTic = 'Y',
                             wIsAirTic = 'Y',
                             wIsCheckInService = 'Y',
                             wIsShowTic = 'Y',
                             wIsVisa = 'Y',
                             wSeqNo = 0,
                             wStatus = 'A',
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetTicketCollectionPointResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wIsFerryTic = result.wHasFerryTic,
                         wIsAirTic = result.wHasAirTic,
                         wIsCheckInService = result.wHasCheckInService,
                         wIsShowTic = result.wHasShowTic,
                         wIsVisa = result.wHasVisa,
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
        #endregion
    }
}
