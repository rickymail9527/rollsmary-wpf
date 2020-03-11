using CRM.UnitTest.MasterService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.UnitTest.Master.ServiceCounter {
    class GetServiceCounterObject {
        #region Filters
        /// <summary>
        /// Get all records object for ServiceCounter
        /// </summary>
        /// <returns></returns>
        public static GetServiceCounterRt GetAllRecordsObject() {
            GetServiceCounterRt _rt = new GetServiceCounterRt() {
                pDefaultHotelCode = string.Empty,
                pRegion = string.Empty,
                pName = string.Empty,
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get all records object for ServiceCounter
        /// </summary>
        /// <returns></returns>
        public static GetServiceCounterContactRt GetAllRecordsObjectForServiceCounterContact() {
            GetServiceCounterContactRt _rt = new GetServiceCounterContactRt() {
                wSeriverCounterRid = 0
            };

            return _rt;
        }

        /// <summary>
        /// Get active records object for ServiceCounter
        /// </summary>
        /// <returns></returns>
        public static GetServiceCounterRt GetActiveRecordsObject() {
            GetServiceCounterRt _rt = new GetServiceCounterRt() {
                pDefaultHotelCode = string.Empty,
                pRegion = string.Empty,
                pName = string.Empty,
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get terminated records object for ServiceCounter
        /// </summary>
        /// <returns></returns>
        public static GetServiceCounterRt GetTerminatedRecordsObject() {
            GetServiceCounterRt _rt = new GetServiceCounterRt() {
                pDefaultHotelCode = string.Empty,
                pRegion = string.Empty,
                pName = string.Empty,
                pStatus = 'T',
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get by default hotel code records object for ServiceCounter
        /// </summary>
        /// <returns></returns>
        public static GetServiceCounterRt GetByHotelRecordsObject() {
            GetServiceCounterRt _rt = new GetServiceCounterRt() {
                pDefaultHotelCode = "12",
                pRegion = string.Empty,
                pName = string.Empty,
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get by region records object for ServiceCounter
        /// </summary>
        /// <returns></returns>
        public static GetServiceCounterRt GetByRegionRecordsObject() {
            GetServiceCounterRt _rt = new GetServiceCounterRt() {
                pDefaultHotelCode = string.Empty,
                pRegion = "CN",
                pName = string.Empty,
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get by region records object for ServiceCounter
        /// </summary>
        /// <returns></returns>
        public static GetServiceCounterRt GetByNameRecordsObject() {
            GetServiceCounterRt _rt = new GetServiceCounterRt() {
                pDefaultHotelCode = string.Empty,
                pRegion = string.Empty,
                pName = "China SC1",
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get by region records object for ServiceCounter
        /// </summary>
        /// <returns></returns>
        public static GetServiceCounterRt GetAllFilterServiceCounterObject() {
            GetServiceCounterRt _rt = new GetServiceCounterRt() {
                pDefaultHotelCode = "星",
                pRegion = "CN",
                pName = "China SC1",
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };
            return _rt;
        }


        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get the service counter contact object
        /// </summary>
        /// <returns></returns>
        public static SetServiceCounterContactResult[] GetServiceCounterContactsObject() {
            List<GetServiceCounterContactResult> ServiceCounterContactData = new List<MasterService.GetServiceCounterContactResult>();
            ServiceCounterContactData.Add(new GetServiceCounterContactResult() {
                RowID = 0,
                wSeriverCounterRid = 0,
                wDepartmentCode = "HR",
                wContactType = "CSSMS",
                wTel = "1112223336",
                wEmail = "sc@test.com",
                wIsUsingApp = 'N',
                wSeqNo = 0,
                wCrtBy = 1,
                wCrtDt = DateTime.Now,
                wUpdBy = 1,
                wUpdDt = DateTime.Now,

            });
            List<SetServiceCounterContactResult> _pLst = new List<SetServiceCounterContactResult>();

            foreach (GetServiceCounterContactResult item in ServiceCounterContactData) {
                _pLst.Add(new SetServiceCounterContactResult {
                    RowID = item.RowID,
                    wSeriverCounterRid = item.wSeriverCounterRid,
                    wDepartmentCode = item.wDepartmentCode,
                    wContactType = item.wContactType,
                    wTel = item.wTel,
                    wEmail = item.wEmail,
                    wIsUsingApp = item.wIsUsingApp,
                    wSeqNo = item.wSeqNo,
                    wCrtBy = item.wCrtBy,
                    wCrtDt = item.wCrtDt,
                    wUpdBy = item.wUpdBy,
                    wUpdDt = item.wUpdDt,
                });
            }
            return _pLst.ToArray();
        }

        /// <summary>
        /// Get service counter object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionStrCounterRt GetServiceCounterObjectWithAllFields(ActionType type, GetServiceCounterResult result = null) {
            ActionStrCounterRt rtn = new ActionStrCounterRt();
            ActionStrCounterResult actionResult = new ActionStrCounterResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pServiceCounterResult = new SetServiceCounterResult() {
                        RowID = 0,
                        wCode = Common.RandomString(3),
                        wName = Common.RandomString(5),
                        wSmsRoomID = 1,
                        wRegion = "CN",
                        wRollexCompNo = 10,
                        wDefaultHotelCode = Common.RandomString(2),
                        wCurrCode = "HKD",
                        wRemark = "Remarks",
                        wSeqNo = 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pServiceCounterResult = new SetServiceCounterResult() {
                        RowID = result.RowID,
                        wCode = result.wCode,
                        wName = result.wName,
                        wSmsRoomID = result.wSmsRoomID,
                        wRegion = result.wRegion,
                        wRollexCompNo = result.wRollexCompNo,
                        wDefaultHotelCode = result.wDefaultHotelCode,
                        wCurrCode = result.wCurrCode,
                        wRemark = result.wRemark,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get service counter object with required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionStrCounterRt GetServiceCounterObjectWithRequiredFields(ActionType type, GetServiceCounterResult result = null) {
            ActionStrCounterRt rtn = new ActionStrCounterRt();
            ActionStrCounterResult actionResult = new ActionStrCounterResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pServiceCounterResult = new SetServiceCounterResult() {
                        RowID = 0,
                        wCode = Common.RandomString(3),
                        wName = Common.RandomString(5),
                        wSmsRoomID = null,
                        wRegion = "CN",
                        wRollexCompNo = null,
                        wDefaultHotelCode = null,
                        wCurrCode = "HKD",
                        wRemark = null,
                        wSeqNo = 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pServiceCounterResult = new SetServiceCounterResult() {
                        RowID = result.RowID,
                        wCode = result.wCode,
                        wName = result.wName,
                        wSmsRoomID = result.wSmsRoomID,
                        wRegion = result.wRegion,
                        wRollexCompNo = result.wRollexCompNo,
                        wDefaultHotelCode = result.wDefaultHotelCode,
                        wCurrCode = result.wCurrCode,
                        wRemark = result.wRemark,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get service counter object with missing required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionStrCounterRt GetServiceCounterObjectWithMissingRequiredFields(ActionType type, GetServiceCounterResult result = null) {
            ActionStrCounterRt rtn = new ActionStrCounterRt();
            ActionStrCounterResult actionResult = new ActionStrCounterResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pServiceCounterResult = new SetServiceCounterResult() {
                        RowID = 0,
                        //wCode = missing,
                        wName = Common.RandomString(5),
                        wSmsRoomID = null,
                        wRegion = "CN",
                        wRollexCompNo = null,
                        wDefaultHotelCode = null,
                        wCurrCode = "HKD",
                        wRemark = null,
                        wSeqNo = 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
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
        /// Get service counter object with chinese code and name
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionStrCounterRt GetServiceCounterObjectWithChinesCodeAndName(ActionType type, GetServiceCounterResult result = null) {
            ActionStrCounterRt rtn = new ActionStrCounterRt();
            ActionStrCounterResult actionResult = new ActionStrCounterResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pServiceCounterResult = new SetServiceCounterResult() {
                        RowID = 0,
                        wCode = "星際酒店(澳門)",
                        wName = "星際酒店(澳門)",
                        wSmsRoomID = 1,
                        wRegion = "CN",
                        wRollexCompNo = 10,
                        wDefaultHotelCode = Common.RandomString(2),
                        wCurrCode = "HKD",
                        wRemark = "Remarks",
                        wSeqNo = 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pServiceCounterResult = new SetServiceCounterResult() {
                        RowID = result.RowID,
                        wCode = result.wCode,
                        wName = result.wName,
                        wSmsRoomID = result.wSmsRoomID,
                        wRegion = result.wRegion,
                        wRollexCompNo = result.wRollexCompNo,
                        wDefaultHotelCode = result.wDefaultHotelCode,
                        wCurrCode = result.wCurrCode,
                        wRemark = result.wRemark,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get service counter object with code exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionStrCounterRt GetServiceCounterObjectWithCodeExceedingMaxLength(ActionType type, GetServiceCounterResult result = null) {
            ActionStrCounterRt rtn = new ActionStrCounterRt();
            ActionStrCounterResult actionResult = new ActionStrCounterResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pServiceCounterResult = new SetServiceCounterResult() {
                        RowID = 0,
                        wCode = Common.RandomString(50),
                        wName = Common.RandomString(5),
                        wSmsRoomID = 1,
                        wRegion = "CN",
                        wRollexCompNo = 10,
                        wDefaultHotelCode = Common.RandomString(2),
                        wCurrCode = "HKD",
                        wRemark = "Remarks",
                        wSeqNo = 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pServiceCounterResult = new SetServiceCounterResult() {
                        RowID = result.RowID,
                        wCode = result.wCode,
                        wName = result.wName,
                        wSmsRoomID = result.wSmsRoomID,
                        wRegion = result.wRegion,
                        wRollexCompNo = result.wRollexCompNo,
                        wDefaultHotelCode = result.wDefaultHotelCode,
                        wCurrCode = result.wCurrCode,
                        wRemark = result.wRemark,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }

        /// <summary>
        /// Get service counter object with name exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static ActionStrCounterRt GetServiceCounterObjectWithNameExceedingMaxLength(ActionType type, GetServiceCounterResult result = null) {
            ActionStrCounterRt rtn = new ActionStrCounterRt();
            ActionStrCounterResult actionResult = new ActionStrCounterResult();

            switch (type) {

                case ActionType.INSERT:

                    actionResult.pServiceCounterResult = new SetServiceCounterResult() {
                        RowID = 0,
                        wCode = Common.RandomString(5),
                        wName = Common.RandomString(50),
                        wSmsRoomID = 1,
                        wRegion = "CN",
                        wRollexCompNo = 10,
                        wDefaultHotelCode = Common.RandomString(2),
                        wCurrCode = "HKD",
                        wRemark = "Remarks",
                        wSeqNo = 0,
                        wStatus = 'A',
                        wCrtDt = DateTime.Now,
                        wCrtBy = 1,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    actionResult.pServiceCounterResult = new SetServiceCounterResult() {
                        RowID = result.RowID,
                        wCode = result.wCode,
                        wName = result.wName,
                        wSmsRoomID = result.wSmsRoomID,
                        wRegion = result.wRegion,
                        wRollexCompNo = result.wRollexCompNo,
                        wDefaultHotelCode = result.wDefaultHotelCode,
                        wCurrCode = result.wCurrCode,
                        wRemark = result.wRemark,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                    };

                    break;

            }
            rtn.pResult = actionResult;
            return rtn;
        }
        #endregion
    }
}
