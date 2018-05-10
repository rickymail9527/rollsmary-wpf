using CRM.UnitTest.MasterService;
using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.UnitTest.Master.Route {
    class GetRouteObject {
        #region Filters
        /// <summary>
        /// Get all records object for route
        /// </summary>
        /// <returns></returns>
        public static GetRouteRt GetAllRecordsObject() {
            GetRouteRt _rt = new GetRouteRt() {
                pwVehicle = "",
                pwRouteFrom = "",
                pwRouteTo =  "",
                pwStatus = "",
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get active records object for route
        /// </summary>
        /// <returns></returns>
        public static GetRouteRt GetActiveRecordsObject() {
            GetRouteRt _rt = new GetRouteRt() {
                pwVehicle = "",
                pwRouteFrom = "",
                pwRouteTo = "",
                pwStatus = "A",
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get terminated records object for route
        /// </summary>
        /// <returns></returns>
        public static GetRouteRt GetTerminatedRecordsObject() {
            GetRouteRt _rt = new GetRouteRt() {
                pwVehicle = "",
                pwRouteFrom = "",
                pwRouteTo = "",
                pwStatus = "T",
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get vehicle records object for route
        /// </summary>
        /// <returns></returns>
        public static GetRouteRt GetVehicleRecordsObject() {
            GetRouteRt _rt = new GetRouteRt() {
                pwVehicle = "HELI",
                pwRouteFrom = "",
                pwRouteTo = "",
                pwStatus = "",
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get route from records object for route
        /// </summary>
        /// <returns></returns>
        public static GetRouteRt GetRouteFromRecordsObject() {
            GetRouteRt _rt = new GetRouteRt() {
                pwVehicle = "HELI",
                pwRouteFrom = "KLT",
                pwRouteTo = "",
                pwStatus = "",
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get route to records object for route
        /// </summary>
        /// <returns></returns>
        public static GetRouteRt GetRouteToRecordsObject() {
            GetRouteRt _rt = new GetRouteRt() {
                pwVehicle = "HELI",
                pwRouteFrom = "KLT",
                pwRouteTo = "MFT",
                pwStatus = "",
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get all filter route object for route
        /// </summary>
        /// <returns></returns>
        public static GetRouteRt GetAllFilterRouteObject() {
            GetRouteRt _rt = new GetRouteRt() {
                pwVehicle = "HELI",
                pwRouteFrom = "KLT",
                pwRouteTo = "MFT",
                pwStatus = "A",
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }
        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get hotel object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetRouteRt GetRouteObjectWithAllFields(ActionType type, GetRouteResult result = null) {
            List<SetRouteResult> list = new List<SetRouteResult>();
            SetRouteRt rtn = new SetRouteRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetRouteResult {

                             RowID = 0,
                             wRouteFrom = "KLT",
                             wRouteTo = "MFT",
                             wVehicle = "FERRY",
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
                     new SetRouteResult {
                         RowID = result.RowID,
                         wRouteFrom = result.wRouteFrom,
                         wRouteTo = result.wRouteTo,
                         wVehicle = result.wVehicle,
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
        /// Get hotel object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetRouteRt GetRouteObjectWithMissingRequiredFields(ActionType type, GetRouteResult result = null) {
            List<SetRouteResult> list = new List<SetRouteResult>();
            SetRouteRt rtn = new SetRouteRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetRouteResult {

                             RowID = 0,
                             //wRouteFrom = "KLT",//missing
                             wRouteTo = "MFT",
                             wVehicle = "FERRY",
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
