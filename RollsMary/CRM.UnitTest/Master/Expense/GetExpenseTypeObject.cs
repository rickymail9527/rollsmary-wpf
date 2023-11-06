using CRM.UnitTest.MasterService;
using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.UnitTest.Master.Expense {
    class GetExpenseTypeObject {
        #region Filters
        /// <summary>
        /// Get all records object for expense type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseTypeRt GetAllRecordsObject() {
            GetExpenseTypeRt _rt = new GetExpenseTypeRt() {
                pwExpenseCategory = string.Empty,
                pwCode = string.Empty,
                pName = string.Empty,
                pStatus = string.Empty,
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get active records object for expense type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseTypeRt GetActiveRecordsObject() {
            GetExpenseTypeRt _rt = new GetExpenseTypeRt() {
                pwExpenseCategory = string.Empty,
                pwCode = string.Empty,
                pName = string.Empty,
                pStatus = "A",
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get terminated records object for expense type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseTypeRt GetTerminatedRecordsObject() {
            GetExpenseTypeRt _rt = new GetExpenseTypeRt() {
                pwExpenseCategory = string.Empty,
                pwCode = string.Empty,
                pName = string.Empty,
                pStatus = "T",
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get expense category records object for expense type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseTypeRt GetExpenseCategoryRecordsObject() {
            GetExpenseTypeRt _rt = new GetExpenseTypeRt() {
                pwExpenseCategory = "FB",
                pwCode = string.Empty,
                pName = string.Empty,
                pStatus = string.Empty,
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get name records object for expense type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseTypeRt GetNameRecordsObject() {
            GetExpenseTypeRt _rt = new GetExpenseTypeRt() {
                pwExpenseCategory = string.Empty,
                pwCode = string.Empty,
                pName = "Restorent",
                pStatus = string.Empty,
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get code records object for expense type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseTypeRt GetCodeRecordsObject() {
            GetExpenseTypeRt _rt = new GetExpenseTypeRt() {
                pwExpenseCategory = string.Empty,
                pwCode = "REST",
                pName = string.Empty,
                pStatus = string.Empty,
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }

        /// <summary>
        /// Get all filter object for expense type
        /// </summary>
        /// <returns></returns>
        public static GetExpenseTypeRt GetAllFilterExpenseTypeObject() {
            GetExpenseTypeRt _rt = new GetExpenseTypeRt() {
                pwExpenseCategory = "FB",
                pwCode = "REST",
                pName = "Restorent",
                pStatus = "A",
                pwLangCd = "en-GB",
                bPageNum = 1,
                bPageSize = Int32.MaxValue
            };

            return _rt;
        }
        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get expense type object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetExpenseTypeRt GetExpenseTypeObjectWithAllFields(ActionType type, GetExpenseTypeResult result = null) {
            List<SetExpenseTypeResult> list = new List<SetExpenseTypeResult>();
            SetExpenseTypeRt rtn = new SetExpenseTypeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetExpenseTypeResult {

                             RowID = 0,
                             wCode = Common.RandomString(3),
                             wName = Common.RandomString(5),
                             wExpenseCategory = "EN",
                             wGiftType = "02",
                             wGiftSubtype = "0103",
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
                     new SetExpenseTypeResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wExpenseCategory = result.wExpenseCategory,
                         wGiftType = result.wGiftType,
                         wGiftSubtype = result.wGiftSubtype,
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
        /// Get expense type object with name exceeding maxlength
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetExpenseTypeRt GetExpenseTypeObjectWithNameExceedingMaxLength(ActionType type, GetExpenseTypeResult result = null) {
            List<SetExpenseTypeResult> list = new List<SetExpenseTypeResult>();
            SetExpenseTypeRt rtn = new SetExpenseTypeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetExpenseTypeResult {

                             RowID = 0,
                             wCode = Common.RandomString(3),
                             wName = Common.RandomString(200),
                             wExpenseCategory = "EN",
                             wGiftType = "02",
                             wGiftSubtype = "0103",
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
                     new SetExpenseTypeResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wExpenseCategory = result.wExpenseCategory,
                         wGiftType = result.wGiftType,
                         wGiftSubtype = result.wGiftSubtype,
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
        /// Get expense type object with code exceeding maxlength
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetExpenseTypeRt GetExpenseTypeObjectWithCodeExceedingMaxLength(ActionType type, GetExpenseTypeResult result = null) {
            List<SetExpenseTypeResult> list = new List<SetExpenseTypeResult>();
            SetExpenseTypeRt rtn = new SetExpenseTypeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetExpenseTypeResult {

                             RowID = 0,
                             wCode = Common.RandomString(100),
                             wName = Common.RandomString(5),
                             wExpenseCategory = "EN",
                             wGiftType = "02",
                             wGiftSubtype = "0103",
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
                     new SetExpenseTypeResult {
                         RowID = result.RowID,
                         wCode = result.wCode,
                         wName = result.wName,
                         wExpenseCategory = result.wExpenseCategory,
                         wGiftType = result.wGiftType,
                         wGiftSubtype = result.wGiftSubtype,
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
        /// Get expense type object with missing required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetExpenseTypeRt GetExpenseTypeObjectWithMissingRequiredFields(ActionType type, GetExpenseTypeResult result = null) {
            List<SetExpenseTypeResult> list = new List<SetExpenseTypeResult>();
            SetExpenseTypeRt rtn = new SetExpenseTypeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetExpenseTypeResult {

                             RowID = 0,
                             //missing
                             //wCode = string.Empty,
                             //wName = string.Empty,
                             wExpenseCategory = "EN",
                             wGiftType = "02",
                             wGiftSubtype = "0103",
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

        /// <summary>
        /// Get expense type object with chinese code and name
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetExpenseTypeRt GetExpenseTypeObjectWithChineseCodeAndName(ActionType type, GetExpenseTypeResult result = null) {
            List<SetExpenseTypeResult> list = new List<SetExpenseTypeResult>();
            SetExpenseTypeRt rtn = new SetExpenseTypeRt();

            switch (type) {

                case ActionType.INSERT:
                    list.Add(
                         new SetExpenseTypeResult {

                             RowID = 0,
                             wCode = "實踐",
                             wName = "印度",
                             wExpenseCategory = "EN",
                             wGiftType = "02",
                             wGiftSubtype = "0103",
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
