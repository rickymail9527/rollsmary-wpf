using CRM.UnitTest.MasterService;
using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.IO;

namespace CRM.UnitTest.Master.Hotel {
    class GetHotelSettingObject {

        #region Filters
        /// <summary>
        /// Get all records object for hotel
        /// </summary>
        /// <returns></returns>
        public static GetHotelRt GetAllRecordsObject() {
            GetHotelRt _rt = new GetHotelRt() {
                pStatus = ' ',
                bLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get active records object for hotel
        /// </summary>
        /// <returns></returns>
        public static GetHotelRt GetActiveRecordsObject() {
            GetHotelRt _rt = new GetHotelRt() {
                pStatus = 'A',
                bLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get terminated records object for hotel
        /// </summary>
        /// <returns></returns>
        public static GetHotelRt GetTerminatedRecordsObject() {
            GetHotelRt _rt = new GetHotelRt() {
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
        /// Get hotel object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRt GetHotelObjectWithAllFields(ActionType type, GetHotelResult result = null) {
            List<SetHotelResult> list = new List<SetHotelResult>();
            SetHotelRt rtn = new SetHotelRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetHotelResult {

                             wCode = Common.RandomString(3),
                             wName = Common.RandomString(10),
                             wEname = Common.RandomString(10),
                             wJname = Common.RandomString(10),
                             wThname = Common.RandomString(10),
                             wKname = Common.RandomString(10),
                             wRegion = "CN",
                             wDistrictCd = "ZHU",
                             wCurrCode = "HKD",
                             wIsBase = '1',
                             wAddress = "address of home",
                             wRemark = "Remark",
                             wSmsRemark = "SMS Remarks",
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
                     new SetHotelResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wEname = result.wEname,
                         wJname = result.wJname,
                         wThname = result.wThname,
                         wKname = result.wKname,
                         wRegion = result.wRegionCode,
                         wDistrictCd = result.wDistrictCd,
                         wCurrCode = result.wCurrCode,
                         wIsBase = result.wIsBase,
                         wAddress = result.wAddress,
                         wRemark = result.wRemark,
                         wSmsRemark = result.wSmsRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdDt = DateTime.Now,
                         wUpdBy = 1,
                     });
                    break;

            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get hotel object with only required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRt GetHotelObjectWithRequiredFields(ActionType type, GetHotelResult result = null) {
            List<SetHotelResult> list = new List<SetHotelResult>();
            SetHotelRt rtn = new SetHotelRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetHotelResult {
                             wCode = Common.RandomString(3),
                             wName = Common.RandomString(10),
                             wEname = Common.RandomString(10),
                             wJname = Common.RandomString(10),
                             wThname = Common.RandomString(10),
                             wKname = Common.RandomString(10),
                             wIsBase = '0',
                             wRegion = "CN",
                             wDistrictCd = "ZHU",
                             wCurrCode = "HKD",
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
                     new SetHotelResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wEname = result.wEname,
                         wJname = result.wJname,
                         wThname = result.wThname,
                         wKname = result.wKname,
                         wIsBase = result.wIsBase,
                         wRegion = result.wRegionCode,
                         wDistrictCd = result.wDistrictCd,
                         wCurrCode = result.wCurrCode,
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
        /// Get hotel object with some missing required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRt GetHotelObjectWithMissingRequiredFields(ActionType type, GetHotelResult result = null) {
            List<SetHotelResult> list = new List<SetHotelResult>();
            SetHotelRt rtn = new SetHotelRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetHotelResult {
                             //wCode = missing
                             wName = Common.RandomString(10),
                             wEname = Common.RandomString(10),
                             wJname = Common.RandomString(10),
                             wThname = Common.RandomString(10),
                             wKname = Common.RandomString(10),
                             wIsBase = '0',
                             wRegion = "CN",
                             wDistrictCd = "ZHU",
                             wCurrCode = "HKD",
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
        /// Get hotel object with code length greater than 20 chars
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRt GetHotelObjectWithCodeExceedingMaxLength(ActionType type, GetHotelResult result = null) {
            List<SetHotelResult> list = new List<SetHotelResult>();
            SetHotelRt rtn = new SetHotelRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetHotelResult {

                             wCode = Common.RandomString(25),
                             wName = Common.RandomString(10),
                             wEname = Common.RandomString(10),
                             wJname = Common.RandomString(10),
                             wThname = Common.RandomString(10),
                             wKname = Common.RandomString(10),
                             wRegion = "CN",
                             wDistrictCd = "ZHU",
                             wCurrCode = "HKD",
                             wIsBase = '1',
                             wAddress = "address of home",
                             wRemark = "Remark",
                             wSmsRemark = "SMS Remarks",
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
                     new SetHotelResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wEname = result.wEname,
                         wJname = result.wJname,
                         wThname = result.wThname,
                         wKname = result.wKname,
                         wRegion = result.wRegionCode,
                         wDistrictCd = result.wDistrictCd,
                         wCurrCode = result.wCurrCode,
                         wIsBase = result.wIsBase,
                         wAddress = result.wAddress,
                         wRemark = result.wRemark,
                         wSmsRemark = result.wSmsRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdDt = DateTime.Now,
                         wUpdBy = 1,
                     });
                    break;

            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get hotel object with name length greater than 200 chars
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRt GetHotelObjectWithNameExceedingMaxLength(ActionType type, GetHotelResult result = null) {
            List<SetHotelResult> list = new List<SetHotelResult>();
            SetHotelRt rtn = new SetHotelRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetHotelResult {

                             wCode = Common.RandomString(3),
                             wName = Common.RandomString(205),
                             wEname = Common.RandomString(10),
                             wJname = Common.RandomString(10),
                             wThname = Common.RandomString(10),
                             wKname = Common.RandomString(10),
                             wRegion = "CN",
                             wDistrictCd = "ZHU",
                             wCurrCode = "HKD",
                             wIsBase = '1',
                             wAddress = "address of home",
                             wRemark = "Remark",
                             wSmsRemark = "SMS Remarks",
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
                     new SetHotelResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wEname = result.wEname,
                         wJname = result.wJname,
                         wThname = result.wThname,
                         wKname = result.wKname,
                         wRegion = result.wRegionCode,
                         wDistrictCd = result.wDistrictCd,
                         wCurrCode = result.wCurrCode,
                         wIsBase = result.wIsBase,
                         wAddress = result.wAddress,
                         wRemark = result.wRemark,
                         wSmsRemark = result.wSmsRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdDt = DateTime.Now,
                         wUpdBy = 1,
                     });
                    break;

            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get hotel object with chinese code
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetHotelRt GetHotelObjectWithChineseCode(ActionType type, GetHotelResult result = null) {
            List<SetHotelResult> list = new List<SetHotelResult>();
            SetHotelRt rtn = new SetHotelRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetHotelResult {

                             wCode = "只依靠下線開工",
                             wName = Common.RandomString(10),
                             wEname = Common.RandomString(10),
                             wJname = Common.RandomString(10),
                             wThname = Common.RandomString(10),
                             wKname = Common.RandomString(10),
                             wRegion = "CN",
                             wDistrictCd = "ZHU",
                             wCurrCode = "HKD",
                             wIsBase = '1',
                             wAddress = "address of home",
                             wRemark = "Remark",
                             wSmsRemark = "SMS Remarks",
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
                     new SetHotelResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wEname = result.wEname,
                         wJname = result.wJname,
                         wThname = result.wThname,
                         wKname = result.wKname,
                         wRegion = result.wRegionCode,
                         wDistrictCd = result.wDistrictCd,
                         wCurrCode = result.wCurrCode,
                         wIsBase = result.wIsBase,
                         wAddress = result.wAddress,
                         wRemark = result.wRemark,
                         wSmsRemark = result.wSmsRemark,
                         wSeqNo = result.wSeqNo,
                         wStatus = result.wStatus,
                         wUpdDt = DateTime.Now,
                         wUpdBy = 1,
                     });
                    break;

            }
            rtn.pLst = list.ToArray();
            return rtn;
        }
        #endregion

    }
}
