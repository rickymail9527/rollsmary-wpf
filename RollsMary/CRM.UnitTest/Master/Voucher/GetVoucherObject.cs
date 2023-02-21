using CRM.UnitTest.ShareService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.UnitTest.Master.Voucher {
    class GetVoucherObject {
        #region Filters
        /// <summary>
        /// Get filter object for Selling Counter
        /// </summary>
        /// <returns></returns>
        public static GetVoucherRt GetFilterObjectForSellingCounter() {
            GetVoucherRt _rt = new GetVoucherRt() {
                pCounterRID = 19000000010333,
                pCorpordateRID = 0,
                pVoucherRefNo = 0,
                pVoucherType = string.Empty,
                pStatus = ' ',
                bPageSize = Int32.MaxValue,
                bPageNum = 1,
                bLangCd = "en-GB"
            };

            return _rt;
        }

        /// <summary>
        /// Get filter object for Line Group
        /// </summary>
        /// <returns></returns>
        public static GetVoucherRt GetFilterObjectForLineGroup() {
            GetVoucherRt _rt = new GetVoucherRt() {
                pCounterRID = 0,
                pCorpordateRID = 221,
                pVoucherRefNo = 0,
                pVoucherType = string.Empty,
                pStatus = ' ',
                bPageSize = Int32.MaxValue,
                bPageNum = 1,
                bLangCd = "en-GB"
            };

            return _rt;
        }

        /// <summary>
        /// Get filter object for Voucher Number
        /// </summary>
        /// <returns></returns>
        public static GetVoucherRt GetFilterObjectForVoucherNumber() {
            GetVoucherRt _rt = new GetVoucherRt() {
                pCounterRID = 0,
                pCorpordateRID = 0,
                pVoucherRefNo = 1254,
                pVoucherType = string.Empty,
                pStatus = ' ',
                bPageSize = Int32.MaxValue,
                bPageNum = 1,
                bLangCd = "en-GB"
            };

            return _rt;
        }

        /// <summary>
        /// Get filter object for Voucher Type
        /// </summary>
        /// <returns></returns>
        public static GetVoucherRt GetFilterObjectForVoucherType() {
            GetVoucherRt _rt = new GetVoucherRt() {
                pCounterRID = 0,
                pCorpordateRID = 0,
                pVoucherRefNo = 0,
                pVoucherType = "Voucher",
                pStatus = ' ',
                bPageSize = Int32.MaxValue,
                bPageNum = 1,
                bLangCd = "en-GB"
            };

            return _rt;
        }

        /// <summary>
        /// Get all filter object for Voucher list
        /// </summary>
        /// <returns></returns>
        public static GetVoucherRt GetAllFilterObjectForVoucherList() {
            GetVoucherRt _rt = new GetVoucherRt() {
                pCounterRID = 19000000010333,
                pCorpordateRID = 221,
                pVoucherRefNo = 1254,
                pVoucherType = "Voucher",
                pStatus = ' ',
                bPageSize = Int32.MaxValue,
                bPageNum = 1,
                bLangCd = "en-GB"
            };

            return _rt;
        }
        #endregion

        #region Insert Update Delete
        /// <summary>
        /// Get voucher object with all fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetVoucherRt GetVoucherObjectWithAllFields(ActionType type, GetVoucherResult result = null) {
            List<SetVoucherResult> list = new List<SetVoucherResult>();
            SetVoucherRt rtn = new SetVoucherRt();

            switch (type) {
                case ActionType.INSERT:
                    int wFirstVoucher = 1;
                    int wLastVoucher = 3;
                    for (int i = wFirstVoucher; i < wLastVoucher + 1; i++) {
                        list.Add(
                         new SetVoucherResult {
                             RowID = 0,
                             wCorporateRID = 221,
                             wCounterRID = 0,
                             wRemark = "Remark",
                             wVoucherCurrCode = "HKD",
                             wVoucherRefNo = i,
                             wVoucherType = "Voucher",
                             wVoucherValue = 100,
                             wStatus = 'N',
                             wUpdDt = DateTime.Now,
                             wUpdBy = 1
                         });
                    }
                    
                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetVoucherResult {
                         RowID = result.RowID,
                         wCorporateRID = result.wCorporateRID,
                         wCounterRID = result.wCounterRID,
                         wRemark = result.wRemark,
                         wVoucherCurrCode = result.wVoucherCurrCode,
                         wVoucherRefNo = result.wVoucherRefNo,
                         wVoucherType = result.wVoucherType,
                         wVoucherValue = result.wVoucherValue,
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
        /// Get voucher object with required fields
        /// </summary>
        /// <param name="type"></param>
        /// <param name="result"></param>
        /// <returns></returns>
        public static SetVoucherRt GetVoucherObjectWithRequiredFields(ActionType type, GetVoucherResult result = null) {
            List<SetVoucherResult> list = new List<SetVoucherResult>();
            SetVoucherRt rtn = new SetVoucherRt();

            switch (type) {
                case ActionType.INSERT:
                    int wFirstVoucher = 4;
                    int wLastVoucher = 6;
                    for (int i = wFirstVoucher; i < wLastVoucher + 1; i++) {
                        list.Add(
                         new SetVoucherResult {
                             RowID = 0,
                             wCorporateRID = 0,
                             wCounterRID = 0,
                             wRemark = string.Empty,
                             wVoucherCurrCode = "HKD",
                             wVoucherRefNo = i,
                             wVoucherType = "Voucher",
                             wVoucherValue = 100,
                             wStatus = 'N',
                             wUpdDt = DateTime.Now,
                             wUpdBy = 1
                         });
                    }

                    break;
                case ActionType.DELETE:
                case ActionType.UPDATE:
                    list.Add(
                     new SetVoucherResult {
                         RowID = result.RowID,
                         wCorporateRID = result.wCorporateRID,
                         wCounterRID = result.wCounterRID,
                         wRemark = result.wRemark,
                         wVoucherCurrCode = result.wVoucherCurrCode,
                         wVoucherRefNo = result.wVoucherRefNo,
                         wVoucherType = result.wVoucherType,
                         wVoucherValue = result.wVoucherValue,
                         wStatus = result.wStatus,
                         wUpdDt = DateTime.Now,
                         wUpdBy = 1
                     });
                    break;
            }

            rtn.pLst = list.ToArray();
            return rtn;
        }
        #endregion
    }

}
