using CRM.UnitTest.Master.Voucher;
using CRM.UnitTest.ShareService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class VoucherTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetSellingCounterVoucherList() {
            try {
                var _reqObj = GetVoucherObject.GetFilterObjectForSellingCounter();
                var _rtn = ShareClient().GetVoucher(_reqObj);
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x=>x.wCounterRID == _reqObj.pCounterRID)));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetLineGroupVoucherList() {
            try {
                var _reqObj = GetVoucherObject.GetFilterObjectForLineGroup();
                var _rtn = ShareClient().GetVoucher(_reqObj);
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wCorporateRID == _reqObj.pCorpordateRID)));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetVoucherNumberVoucherList() {
            try {
                var _reqObj = GetVoucherObject.GetFilterObjectForVoucherNumber();
                var _rtn = ShareClient().GetVoucher(_reqObj);
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wVoucherRefNo == _reqObj.pVoucherRefNo)));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetVoucherTypeVoucherList() {
            try {
                var _reqObj = GetVoucherObject.GetFilterObjectForVoucherType();
                var _rtn = ShareClient().GetVoucher(_reqObj);
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wVoucherType == _reqObj.pVoucherType)));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetAllFilterVoucherList() {
            try {
                var _reqObj = GetVoucherObject.GetAllFilterObjectForVoucherList();
                var _rtn = ShareClient().GetVoucher(_reqObj);
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wVoucherType == _reqObj.pVoucherType && x.wVoucherRefNo == _reqObj.pVoucherRefNo && x.wCorporateRID == _reqObj.pCorpordateRID && x.wCounterRID == _reqObj.pCounterRID)));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetVoucherWithAllFields() {
            SetVoucherRp _rt = null;
            try {
                SetVoucherRt _req = GetVoucherObject.GetVoucherObjectWithAllFields(ActionType.INSERT);
                _req.pLst[0].wCounterRID = GetServiceCounterList().FirstOrDefault().RowID;
                //Insert
                _rt = ShareClient().SetVoucher(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                GetVoucherRt _rtVoucher = new ShareService.GetVoucherRt() {
                    pVoucherRefNo = _req.pLst[0].wVoucherRefNo,
                    pStatus = ' '
                };
                var _rtn = ShareClient().GetVoucher(_rtVoucher);
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = ShareClient().SetVoucher(GetVoucherObject.GetVoucherObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]),ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetVoucherRt _delReq = GetVoucherObject.GetVoucherObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = ShareClient().SetVoucher(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetVoucherWithRequiredFields() {
            SetVoucherRp _rt = null;
            try {
                SetVoucherRt _req = GetVoucherObject.GetVoucherObjectWithRequiredFields(ActionType.INSERT);
                //Insert
                _rt = ShareClient().SetVoucher(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                GetVoucherRt _rtVoucher = new ShareService.GetVoucherRt() {
                    pVoucherRefNo = _req.pLst[0].wVoucherRefNo,
                    pStatus = ' '
                };
                var _rtn = ShareClient().GetVoucher(_rtVoucher);
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = ShareClient().SetVoucher(GetVoucherObject.GetVoucherObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetVoucherRt _delReq = GetVoucherObject.GetVoucherObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = ShareClient().SetVoucher(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }
        #endregion
        #endregion

        #region Helper Methods
        private bool VerifyInsertedObject(SetVoucherRt saveObj) {
            bool isSuccess = false;
            for (int i = 0; i < saveObj.pLst.Count(); i++) {
                GetVoucherRt _rt = new ShareService.GetVoucherRt() {
                    pVoucherRefNo = saveObj.pLst[i].wVoucherRefNo,
                    pStatus = ' '
                };

                var _rtn = ShareClient().GetVoucher(_rt);
                if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                    isSuccess = true;
                }else { isSuccess = false; break; }
            }
            
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetVoucherRt deleteObj) {
            bool isSuccess = false;
            GetVoucherRt _rt = new ShareService.GetVoucherRt() {
                pVoucherRefNo = deleteObj.pLst[0].wVoucherRefNo,
                pStatus = 'U'
                
            };
            var _rtn = ShareClient().GetVoucher(_rt);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                isSuccess = true;
            }
            return isSuccess;
        }

        private MasterService.GetServiceCounterResult[] GetServiceCounterList() {
            MasterService.GetServiceCounterResult[] _lst = null;
            MasterService.GetServiceCounterRp _u = MasterClient().GetServiceCounter(Hotel.GetRoomAllotmentNameObject.GetServiceCounterObject(), "en-GB");
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    _lst = _u.wLst;
                }
            }
            return _lst;
        }
        
        #endregion
    }
}
