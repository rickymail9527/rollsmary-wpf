using CRM.UnitTest.MasterService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace CRM.UnitTest.Master.TravelAgency {
    class GetTravelAgencyObject {
        #region Filters
        /// <summary>
        /// Get all records object for Travel Agency
        /// </summary>
        /// <returns></returns>
        public static GetTravelAgencyRt GetAllRecordsObject() {
            GetTravelAgencyRt _rt = new GetTravelAgencyRt() {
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
        /// Get active records object for Travel Agency
        /// </summary>
        /// <returns></returns>
        public static GetTravelAgencyRt GetActiveRecordsObject() {
            GetTravelAgencyRt _rt = new GetTravelAgencyRt() {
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
        /// Get terminated records object for Travel Agency
        /// </summary>
        /// <returns></returns>
        public static GetTravelAgencyRt GetTerminatedRecordsObject() {
            GetTravelAgencyRt _rt = new GetTravelAgencyRt() {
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
        /// Get code records object for Travel Agency
        /// </summary>
        /// <returns></returns>
        public static GetTravelAgencyRt GetCodeRecordsObject() {
            GetTravelAgencyRt _rt = new GetTravelAgencyRt() {
                pwCode = "77777",
                pName = string.Empty,
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = "en-GB"
            };
            return _rt;
        }

        /// <summary>
        /// Get name records object for Travel Agency
        /// </summary>
        /// <returns></returns>
        public static GetTravelAgencyRt GetNameRecordsObject() {
            GetTravelAgencyRt _rt = new GetTravelAgencyRt() {
                pwCode = string.Empty,
                pName = "Shree Travel Agency",
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue,
                bLangCd = "en-GB"
            };
            return _rt;
        }

        /// <summary>
        /// Get name records object for Travel Agency
        /// </summary>
        /// <returns></returns>
        public static GetTravelAgencyRt GetAllFilterRecordsObject() {
            GetTravelAgencyRt _rt = new GetTravelAgencyRt() {
                pwCode = "77777",
                pName = "Shree Travel Agency",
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
        /// Get travel agency object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetTravelAgencyRt GetTravelAgencyObjectWithAllFields(ActionType type, GetTravelAgencyResult result = null) {
            List<SetTravelAgencyResult> list = new List<SetTravelAgencyResult>();
            SetTravelAgencyRt rtn = new SetTravelAgencyRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetTravelAgencyResult {
                             RowID = 0,
                             wCode = Common.RandomString(3),
                             wName = Common.RandomString(5),
                             wIsHotel =  'Y' ,
                             wIsAirTic = 'Y' ,
                             wIsShowTic = 'Y' ,
                             wIsTourGuide = 'Y',
                             wIsLeading = 'Y' ,
                             wIsPickup = 'Y' ,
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
                     new SetTravelAgencyResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wIsHotel = result.wIsHotel,
                         wIsAirTic = result.wIsAirTic,
                         wIsShowTic = result.wIsShowTic,
                         wIsTourGuide = result.wIsTourGuide,
                         wIsLeading = result.wIsLeading,
                         wIsPickup = result.wIsPickup,
                         wSeqNo = 0,
                         wStatus = 'A',
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get travel agency object with required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetTravelAgencyRt GetTravelAgencyObjectWithRequiredFields(ActionType type, GetTravelAgencyResult result = null) {
            List<SetTravelAgencyResult> list = new List<SetTravelAgencyResult>();
            SetTravelAgencyRt rtn = new SetTravelAgencyRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetTravelAgencyResult {
                             RowID = 0,
                             wCode = Common.RandomString(3),
                             wName = Common.RandomString(5),
                             wIsHotel = 'N',
                             wIsAirTic = 'N',
                             wIsShowTic = 'N',
                             wIsTourGuide = 'N',
                             wIsLeading = 'N',
                             wIsPickup = 'N',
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
                     new SetTravelAgencyResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wIsHotel = result.wIsHotel,
                         wIsAirTic = result.wIsAirTic,
                         wIsShowTic = result.wIsShowTic,
                         wIsTourGuide = result.wIsTourGuide,
                         wIsLeading = result.wIsLeading,
                         wIsPickup = result.wIsPickup,
                         wSeqNo = 0,
                         wStatus = 'A',
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get travel agency object with missing required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetTravelAgencyRt GetTravelAgencyObjectWithMissingRequiredFields(ActionType type, GetTravelAgencyResult result = null) {
            List<SetTravelAgencyResult> list = new List<SetTravelAgencyResult>();
            SetTravelAgencyRt rtn = new SetTravelAgencyRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetTravelAgencyResult {
                             RowID = 0,
                             //missing
                             //wCode = Common.RandomString(3),
                             //wName = Common.RandomString(5),
                             wIsHotel = 'N',
                             wIsAirTic = 'N',
                             wIsShowTic = 'N',
                             wIsTourGuide = 'N',
                             wIsLeading = 'N',
                             wIsPickup = 'N',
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
        /// Get travel agency object with code exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetTravelAgencyRt GetTravelAgencyObjectWithCodeExceedingMaxLength(ActionType type, GetTravelAgencyResult result = null) {
            List<SetTravelAgencyResult> list = new List<SetTravelAgencyResult>();
            SetTravelAgencyRt rtn = new SetTravelAgencyRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetTravelAgencyResult {
                             RowID = 0,
                             wCode = Common.RandomString(100),
                             wName = Common.RandomString(5),
                             wIsHotel = 'N',
                             wIsAirTic = 'N',
                             wIsShowTic = 'N',
                             wIsTourGuide = 'N',
                             wIsLeading = 'N',
                             wIsPickup = 'N',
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
                     new SetTravelAgencyResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wIsHotel = result.wIsHotel,
                         wIsAirTic = result.wIsAirTic,
                         wIsShowTic = result.wIsShowTic,
                         wIsTourGuide = result.wIsTourGuide,
                         wIsLeading = result.wIsLeading,
                         wIsPickup = result.wIsPickup,
                         wSeqNo = 0,
                         wStatus = 'A',
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get travel agency object with name exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetTravelAgencyRt GetTravelAgencyObjectWithNameExceedingMaxLength(ActionType type, GetTravelAgencyResult result = null) {
            List<SetTravelAgencyResult> list = new List<SetTravelAgencyResult>();
            SetTravelAgencyRt rtn = new SetTravelAgencyRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetTravelAgencyResult {
                             RowID = 0,
                             wCode = Common.RandomString(10),
                             wName = Common.RandomString(100),
                             wIsHotel = 'N',
                             wIsAirTic = 'N',
                             wIsShowTic = 'N',
                             wIsTourGuide = 'N',
                             wIsLeading = 'N',
                             wIsPickup = 'N',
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
                     new SetTravelAgencyResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wIsHotel = result.wIsHotel,
                         wIsAirTic = result.wIsAirTic,
                         wIsShowTic = result.wIsShowTic,
                         wIsTourGuide = result.wIsTourGuide,
                         wIsLeading = result.wIsLeading,
                         wIsPickup = result.wIsPickup,
                         wSeqNo = 0,
                         wStatus = 'A',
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
