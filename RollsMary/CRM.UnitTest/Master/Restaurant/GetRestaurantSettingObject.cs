using CRM.UnitTest.MasterService;
using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;

namespace CRM.UnitTest.Master.Restaurant {
    class GetRestaurantSettingObject {
        #region Filters
        /// <summary>
        /// Get all records object for restaurant setting
        /// </summary>
        /// <returns></returns>
        public static GetRestaurantSettingsRt GetAllRecordsObject() {
            GetRestaurantSettingsRt _rt = new GetRestaurantSettingsRt() {
                pStatus = string.Empty,
                bLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get active records object for restaurant setting
        /// </summary>
        /// <returns></returns>
        public static GetRestaurantSettingsRt GetActiveRecordsObject() {
            GetRestaurantSettingsRt _rt = new GetRestaurantSettingsRt() {
                pStatus = "A",
                bLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get terminated records object for restaurant setting
        /// </summary>
        /// <returns></returns>
        public static GetRestaurantSettingsRt GetTerminatedRecordsObject() {
            GetRestaurantSettingsRt _rt = new GetRestaurantSettingsRt() {
                pStatus = "T",
                bLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }
        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get restaurant object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetRestaurantSettingResult GetRestaurantObjectWithAllFields(ActionType type, GetRestaurantSettingsResult result = null) {
            SetRestaurantSettingResult _rtn = null;          

            switch (type) {

                case ActionType.INSERT:

                    _rtn = new SetRestaurantSettingResult() {
                        RowID = 0,
                        wCuisine = "Fast Food",
                        wHotelRid = 0,
                        wIsBtm = 'Y',
                        wIsSign = 'Y',
                        wLevel = "002",
                        wMenu = Common.RandomString(10),
                        wMinCharge = 100,
                        wName = Common.RandomString(50),
                        wNoOfSeat = 5,
                        wPhone = "9999999999",
                        wRegion = "CN",
                        wSeqNo = 0,
                        wStatus = "A",
                        wWorkHours = "09:00AM - 12:00PM",
                        wAddress = Common.RandomString(100),
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = 1,
                        wCrtDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    _rtn = new SetRestaurantSettingResult() {
                        RowID = result.RowID,
                        wCuisine = result.wCuisine,
                        wHotelRid = result.wHotelRid,
                        wIsBtm = result.wIsBtm,
                        wIsSign = result.wIsSign,
                        wLevel = result.wLevel,
                        wMenu = result.wMenu,
                        wMinCharge = result.wMinCharge,
                        wName = result.wName,
                        wNoOfSeat = result.wNoOfSeat,
                        wPhone = result.wPhone,
                        wRegion = result.wRegionCode,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wWorkHours = result.wWorkHours,
                        wAddress = result.wAddress,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt
                    };

                    break;

            }
            return _rtn;
        }

        /// <summary>
        /// Get restaurant object with required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetRestaurantSettingResult GetRestaurantObjectWithRequiredFields(ActionType type, GetRestaurantSettingsResult result = null) {
            SetRestaurantSettingResult _rtn = null;

            switch (type) {

                case ActionType.INSERT:

                    _rtn = new SetRestaurantSettingResult() {
                        RowID = 0,
                        wCuisine = string.Empty,
                        wHotelRid = 0,
                        wIsBtm = 'N',
                        wIsSign = 'N',
                        wLevel = "00",
                        wMenu = string.Empty,
                        wMinCharge = 0,
                        wName = Common.RandomString(50),
                        wNoOfSeat = 0,
                        wPhone = "0",
                        wRegion = "CN",
                        wSeqNo = 0,
                        wStatus = "A",
                        wWorkHours = string.Empty,
                        wAddress = string.Empty,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = 1,
                        wCrtDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    _rtn = new SetRestaurantSettingResult() {
                        RowID = result.RowID,
                        wCuisine = result.wCuisine,
                        wHotelRid = result.wHotelRid,
                        wIsBtm = result.wIsBtm,
                        wIsSign = result.wIsSign,
                        wLevel = result.wLevel,
                        wMenu = result.wMenu,
                        wMinCharge = result.wMinCharge,
                        wName = result.wName,
                        wNoOfSeat = result.wNoOfSeat,
                        wPhone = result.wPhone,
                        wRegion = result.wRegionCode,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wWorkHours = result.wWorkHours,
                        wAddress = result.wAddress,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt
                    };

                    break;

            }
            return _rtn;
        }

        /// <summary>
        /// Get restaurant object with missing required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetRestaurantSettingResult GetRestaurantObjectWithMissingRequiredFields(ActionType type, GetRestaurantSettingsResult result = null) {
            SetRestaurantSettingResult _rtn = null;            

            switch (type) {

                case ActionType.INSERT:

                    _rtn = new SetRestaurantSettingResult() {
                        RowID = 0,
                        wCuisine = string.Empty,
                        wHotelRid = 0,
                        wIsBtm = 'N',
                        wIsSign = 'N',
                        wLevel = "00",
                        wMenu = string.Empty,
                        wMinCharge = 0,
                        //wName = Common.RandomString(50),missing
                        wNoOfSeat = 0,
                        wPhone = "0",
                        //wRegion = "CN",missing
                        wSeqNo = 0,
                        wStatus = "A",
                        wWorkHours = string.Empty,
                        wAddress = string.Empty,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = 1,
                        wCrtDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    break;

            }
            return _rtn;
        }

        /// <summary>
        /// Get restaurant object with name exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetRestaurantSettingResult GetRestaurantObjectWithNameExceedingMaxLength(ActionType type, GetRestaurantSettingsResult result = null) {
            SetRestaurantSettingResult _rtn = null;
            

            switch (type) {

                case ActionType.INSERT:

                    _rtn = new SetRestaurantSettingResult() {
                        RowID = 0,
                        wCuisine = string.Empty,
                        wHotelRid = 0,
                        wIsBtm = 'N',
                        wIsSign = 'N',
                        wLevel = "00",
                        wMenu = string.Empty,
                        wMinCharge = 0,
                        wName = Common.RandomString(200),
                        wNoOfSeat = 0,
                        wPhone = "922337203685477580",
                        wRegion = "CN",
                        wSeqNo = 0,
                        wStatus = "A",
                        wWorkHours = string.Empty,
                        wAddress = string.Empty,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = 1,
                        wCrtDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    _rtn = new SetRestaurantSettingResult() {
                        RowID = result.RowID,
                        wCuisine = result.wCuisine,
                        wHotelRid = result.wHotelRid,
                        wIsBtm = result.wIsBtm,
                        wIsSign = result.wIsSign,
                        wLevel = result.wLevel,
                        wMenu = result.wMenu,
                        wMinCharge = result.wMinCharge,
                        wName = result.wName,
                        wNoOfSeat = result.wNoOfSeat,
                        wPhone = result.wPhone,
                        wRegion = result.wRegionCode,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wWorkHours = result.wWorkHours,
                        wAddress = result.wAddress,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt
                    };
                    break;

            }
            return _rtn;
        }

        /// <summary>
        /// Get restaurant object with name exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetRestaurantSettingResult GetRestaurantObjectWithCusisneExceedingMaxLength(ActionType type, GetRestaurantSettingsResult result = null) {
            SetRestaurantSettingResult _rtn =null;            

            switch (type) {

                case ActionType.INSERT:

                    _rtn= new SetRestaurantSettingResult() {
                        RowID = 0,
                        wCuisine = Common.RandomString(100),
                        wHotelRid = 0,
                        wIsBtm = 'N',
                        wIsSign = 'N',
                        wLevel = "00",
                        wMenu = string.Empty,
                        wMinCharge = 0,
                        wName = Common.RandomString(50),
                        wNoOfSeat = 0,
                        wPhone = "922337203685477580",
                        wRegion = "CN",
                        wSeqNo = 0,
                        wStatus = "A",
                        wWorkHours = string.Empty,
                        wAddress = string.Empty,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = 1,
                        wCrtDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    _rtn= new SetRestaurantSettingResult() {
                        RowID = result.RowID,
                        wCuisine = result.wCuisine,
                        wHotelRid = result.wHotelRid,
                        wIsBtm = result.wIsBtm,
                        wIsSign = result.wIsSign,
                        wLevel = result.wLevel,
                        wMenu = result.wMenu,
                        wMinCharge = result.wMinCharge,
                        wName = result.wName,
                        wNoOfSeat = result.wNoOfSeat,
                        wPhone = result.wPhone,
                        wRegion = result.wRegionCode,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wWorkHours = result.wWorkHours,
                        wAddress = result.wAddress,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt
                    };
                    break;

            }
            return _rtn;
        }

        /// <summary>
        /// Get restaurant object with address exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetRestaurantSettingResult GetRestaurantObjectWithAddressExceedingMaxLength(ActionType type, GetRestaurantSettingsResult result = null) {
            SetRestaurantSettingResult _rtn = null;            

            switch (type) {

                case ActionType.INSERT:

                    _rtn = new SetRestaurantSettingResult() {
                        RowID = 0,
                        wCuisine = Common.RandomString(10),
                        wHotelRid = 0,
                        wIsBtm = 'N',
                        wIsSign = 'N',
                        wLevel = "00",
                        wMenu = string.Empty,
                        wMinCharge = 0,
                        wName = Common.RandomString(50),
                        wNoOfSeat = 0,
                        wPhone = "922337203685477580",
                        wRegion = "CN",
                        wSeqNo = 0,
                        wStatus = "A",
                        wWorkHours = string.Empty,
                        wAddress = Common.RandomString(400),
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = 1,
                        wCrtDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    _rtn = new SetRestaurantSettingResult() {
                        RowID = result.RowID,
                        wCuisine = result.wCuisine,
                        wHotelRid = result.wHotelRid,
                        wIsBtm = result.wIsBtm,
                        wIsSign = result.wIsSign,
                        wLevel = result.wLevel,
                        wMenu = result.wMenu,
                        wMinCharge = result.wMinCharge,
                        wName = result.wName,
                        wNoOfSeat = result.wNoOfSeat,
                        wPhone = result.wPhone,
                        wRegion = result.wRegionCode,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wWorkHours = result.wWorkHours,
                        wAddress = result.wAddress,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt
                    };
                    break;

            }
            return _rtn;
        }

        /// <summary>
        /// Get restaurant object with address exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetRestaurantSettingResult GetRestaurantObjectWithWorkHoursExceedingMaxLength(ActionType type, GetRestaurantSettingsResult result = null) {
            SetRestaurantSettingResult _rtn = null;            

            switch (type) {

                case ActionType.INSERT:

                    _rtn = new SetRestaurantSettingResult() {
                        RowID = 0,
                        wCuisine = Common.RandomString(10),
                        wHotelRid = 0,
                        wIsBtm = 'N',
                        wIsSign = 'N',
                        wLevel = "00",
                        wMenu = string.Empty,
                        wMinCharge = 0,
                        wName = Common.RandomString(50),
                        wNoOfSeat = 0,
                        wPhone = "922337203685477580",
                        wRegion = "CN",
                        wSeqNo = 0,
                        wStatus = "A",
                        wWorkHours = Common.RandomString(500),
                        wAddress = Common.RandomString(40),
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = 1,
                        wCrtDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    _rtn = new SetRestaurantSettingResult() {
                        RowID = result.RowID,
                        wCuisine = result.wCuisine,
                        wHotelRid = result.wHotelRid,
                        wIsBtm = result.wIsBtm,
                        wIsSign = result.wIsSign,
                        wLevel = result.wLevel,
                        wMenu = result.wMenu,
                        wMinCharge = result.wMinCharge,
                        wName = result.wName,
                        wNoOfSeat = result.wNoOfSeat,
                        wPhone = result.wPhone,
                        wRegion = result.wRegionCode,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wWorkHours = result.wWorkHours,
                        wAddress = result.wAddress,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt
                    };
                    break;

            }
            return _rtn;
        }

        /// <summary>
        /// Get restaurant object with address exceeding max length
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetRestaurantSettingResult GetRestaurantObjectWithMenuExceedingMaxLength(ActionType type, GetRestaurantSettingsResult result = null) {
            SetRestaurantSettingResult _rtn = null;            

            switch (type) {

                case ActionType.INSERT:

                    _rtn = new SetRestaurantSettingResult() {
                        RowID = 0,
                        wCuisine = Common.RandomString(10),
                        wHotelRid = 0,
                        wIsBtm = 'N',
                        wIsSign = 'N',
                        wLevel = "00",
                        wMenu = Common.RandomString(600),
                        wMinCharge = 0,
                        wName = Common.RandomString(50),
                        wNoOfSeat = 0,
                        wPhone = "922337203685477580",
                        wRegion = "CN",
                        wSeqNo = 0,
                        wStatus = "A",
                        wWorkHours = Common.RandomString(50),
                        wAddress = Common.RandomString(40),
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = 1,
                        wCrtDt = DateTime.Now
                    };

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    _rtn = new SetRestaurantSettingResult() {
                        RowID = result.RowID,
                        wCuisine = result.wCuisine,
                        wHotelRid = result.wHotelRid,
                        wIsBtm = result.wIsBtm,
                        wIsSign = result.wIsSign,
                        wLevel = result.wLevel,
                        wMenu = result.wMenu,
                        wMinCharge = result.wMinCharge,
                        wName = result.wName,
                        wNoOfSeat = result.wNoOfSeat,
                        wPhone = result.wPhone,
                        wRegion = result.wRegionCode,
                        wSeqNo = result.wSeqNo,
                        wStatus = result.wStatus,
                        wWorkHours = result.wWorkHours,
                        wAddress = result.wAddress,
                        wUpdBy = 1,
                        wUpdDt = DateTime.Now,
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt
                    };
                    break;

            }
            return _rtn;
        }
        #endregion
    }
}
