using CRM.UnitTest.MasterService;
using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.UnitTest.Master.Expense {
    class GetExpenseSubTypeObject {
        #region Filters
        /// <summary>
        /// Get all records object for expense sub type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseSubtypeRt GetAllRecordsObject() {
            GetExpenseSubtypeRt _rt = new GetExpenseSubtypeRt() {
                wExpenseTypeId = 0,
                pCode = string.Empty,
                pName = string.Empty,
                pStatus = string.Empty,
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get active records object for expense sub type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseSubtypeRt GetActiveRecordsObject() {
            GetExpenseSubtypeRt _rt = new GetExpenseSubtypeRt() {
                wExpenseTypeId = 0,
                pCode = string.Empty,
                pName = string.Empty,
                pStatus = "A",
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get terminated records object for expense sub type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseSubtypeRt GetTerminatedRecordsObject() {
            GetExpenseSubtypeRt _rt = new GetExpenseSubtypeRt() {
                wExpenseTypeId = 0,
                pCode = string.Empty,
                pName = string.Empty,
                pStatus = "T",
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get expense category records object for expense sub type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseSubtypeRt GetExpenseTypeRecordsObject() {
            GetExpenseSubtypeRt _rt = new GetExpenseSubtypeRt() {
                wExpenseTypeId = 19000000010261,
                pCode = string.Empty,
                pName = string.Empty,
                pStatus = string.Empty,
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get name records object for expense sub type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseSubtypeRt GetNameRecordsObject() {
            GetExpenseSubtypeRt _rt = new GetExpenseSubtypeRt() {
                wExpenseTypeId = 0,
                pCode = string.Empty,
                pName = "bgbg",
                pStatus = string.Empty,
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get code records object for expense sub type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseSubtypeRt GetCodeRecordsObject() {
            GetExpenseSubtypeRt _rt = new GetExpenseSubtypeRt() {
                wExpenseTypeId = 0,
                pCode = "1",
                pName = string.Empty,
                pStatus = string.Empty,
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get all filter object for expense sub type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseSubtypeRt GetAllFilterExpenseSubTypeObject() {
            GetExpenseSubtypeRt _rt = new GetExpenseSubtypeRt() {
                wExpenseTypeId = 19000000010261,
                pCode = "1",
                pName = "bgbg",
                pStatus = "T",
                pLangcd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }
        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get expense sub type object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetExpenseSubtypeRt GetExpenseSubTypeObjectWithAllFields(ActionType type, GetExpenseSubtypeResult result = null) {
            List<SetExpenseSubtypeResult> list = new List<SetExpenseSubtypeResult>();
            SetExpenseSubtypeRt rtn = new SetExpenseSubtypeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetExpenseSubtypeResult {

                             RowId = 0,
                             wCode = Common.RandomString(3),
                             wName = Common.RandomString(5),
                             wExpenseTypeId = 19000000010261,
                             wExpCat = "FB",
                             wGiftType = "01",
                             wGiftSubtype = "0102",
                             wStatus = 'A',
                             wSeqNo = 0,
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetExpenseSubtypeResult {
                         RowId = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wExpenseTypeId = result.wExpenseTypeId,
                         wExpCat = result.wExpCatCode,
                         wGiftType = result.wGiftTypeCode,
                         wGiftSubtype = result.wGiftSubtypeCode,
                         wStatus = result.wStatus,
                         wSeqNo = result.wSeqNo,
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;

            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get expense sub type object with name exceeding maxlength
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetExpenseSubtypeRt GetExpenseSubTypeObjectWithNameExceedingMaxLength(ActionType type, GetExpenseSubtypeResult result = null) {
            List<SetExpenseSubtypeResult> list = new List<SetExpenseSubtypeResult>();
            SetExpenseSubtypeRt rtn = new SetExpenseSubtypeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetExpenseSubtypeResult {

                             RowId = 0,
                             wCode = Common.RandomString(3),
                             wName = Common.RandomString(200),
                             wExpenseTypeId = 19000000010261,
                             wExpCat = "FB",
                             wGiftType = "01",
                             wGiftSubtype = "0102",
                             wStatus = 'A',
                             wSeqNo = 0,
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetExpenseSubtypeResult {
                         RowId = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wExpenseTypeId = result.wExpenseTypeId,
                         wExpCat = result.wExpCatCode,
                         wGiftType = result.wGiftTypeCode,
                         wGiftSubtype = result.wGiftSubtypeCode,
                         wStatus = result.wStatus,
                         wSeqNo = result.wSeqNo,
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;

            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get expense sub type object with code exceeding maxlength
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetExpenseSubtypeRt GetExpenseSubTypeObjectWithCodeExceedingMaxLength(ActionType type, GetExpenseSubtypeResult result = null) {
            List<SetExpenseSubtypeResult> list = new List<SetExpenseSubtypeResult>();
            SetExpenseSubtypeRt rtn = new SetExpenseSubtypeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetExpenseSubtypeResult {

                             RowId = 0,
                             wCode = Common.RandomString(100),
                             wName = Common.RandomString(5),
                             wExpenseTypeId = 19000000010261,
                             wExpCat = "FB",
                             wGiftType = "01",
                             wGiftSubtype = "0102",
                             wStatus = 'A',
                             wSeqNo = 0,
                             wCrtBy = 1,
                             wCrtDt = DateTime.Now,
                             wUpdBy = 1,
                             wUpdDt = DateTime.Now,
                         });
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetExpenseSubtypeResult {
                         RowId = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wExpenseTypeId = result.wExpenseTypeId,
                         wExpCat = result.wExpCatCode,
                         wGiftType = result.wGiftTypeCode,
                         wGiftSubtype = result.wGiftSubtypeCode,
                         wStatus = result.wStatus,
                         wSeqNo = result.wSeqNo,
                         wUpdBy = 1,
                         wUpdDt = DateTime.Now,
                     });
                    break;

            }

            rtn.pLst = list.ToArray();
            return rtn;
        }

        /// <summary>
        /// Get expense sub type object with missing required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetExpenseSubtypeRt GetExpenseSubTypeObjectWithMissingRequiredFields(ActionType type, GetExpenseSubtypeResult result = null) {
            List<SetExpenseSubtypeResult> list = new List<SetExpenseSubtypeResult>();
            SetExpenseSubtypeRt rtn = new SetExpenseSubtypeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetExpenseSubtypeResult {

                             RowId = 0,
                             //missing
                             //wCode = Common.RandomString(3),
                             //wName = Common.RandomString(5),
                             wExpenseTypeId = 19000000010261,
                             wExpCat = "FB",
                             wGiftType = "01",
                             wGiftSubtype = "0102",
                             wStatus = 'A',
                             wSeqNo = 0,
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

        /// <summary>
        /// Get expense sub type object with chinese code and name
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetExpenseSubtypeRt GetExpenseSubTypeObjectWithChineseCodeAndName(ActionType type, GetExpenseSubtypeResult result = null) {
            List<SetExpenseSubtypeResult> list = new List<SetExpenseSubtypeResult>();
            SetExpenseSubtypeRt rtn = new SetExpenseSubtypeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetExpenseSubtypeResult {

                             RowId = 0,
                             wCode = "實踐",
                             wName = "印度",
                             wExpenseTypeId = 19000000010261,
                             wExpCat = "FB",
                             wGiftType = "01",
                             wGiftSubtype = "0102",
                             wStatus = 'A',
                             wSeqNo = 0,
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
