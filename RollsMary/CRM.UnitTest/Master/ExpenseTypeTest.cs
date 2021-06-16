using CRM.UnitTest.Master.Expense;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class ExpenseTypeTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllExpenseTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseType(GetExpenseTypeObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveExpenseTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseType(GetExpenseTypeObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedExpenseTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseType(GetExpenseTypeObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetCodeExpenseTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseType(GetExpenseTypeObject.GetCodeRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wCode == "REST")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetNameExpenseTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseType(GetExpenseTypeObject.GetNameRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wName == "Restorent")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetExpenseCategoryExpenseTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseType(GetExpenseTypeObject.GetExpenseCategoryRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wExpenseCategory == "FB")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetAllFilterExpenseTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseType(GetExpenseTypeObject.GetAllFilterExpenseTypeObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wExpenseCategory == "FB" && x.wCode == "REST" && x.wName == "Restorent")));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetExpenseWithAllFields() {
            SetExpenseTypeRp _rt = null;
            try {
                SetExpenseTypeRt _req = GetExpenseTypeObject.GetExpenseTypeObjectWithAllFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetExpenseType(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllExpenseTypeList
                var _rtn = ShareClient().GetExpenseType(GetExpenseTypeObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetExpenseType(GetExpenseTypeObject.GetExpenseTypeObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetExpenseTypeRt _delReq = GetExpenseTypeObject.GetExpenseTypeObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetExpenseType(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetExpenseWithNameExceedingMaxLength() {
            SetExpenseTypeRp _rt = null;
            try {
                SetExpenseTypeRt _req = GetExpenseTypeObject.GetExpenseTypeObjectWithNameExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetExpenseType(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetExpenseWithCodeExceedingMaxLength() {
            SetExpenseTypeRp _rt = null;
            try {
                SetExpenseTypeRt _req = GetExpenseTypeObject.GetExpenseTypeObjectWithCodeExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetExpenseType(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetExpenseTypeWithChinesCodeAndName() {
            SetExpenseTypeRp _rt = null;
            try {
                SetExpenseTypeRt _req = GetExpenseTypeObject.GetExpenseTypeObjectWithChineseCodeAndName(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetExpenseType(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }
        #endregion
        #endregion

        #region Negative Scenarios
        #region Insert
        [TestMethod]
        public void SetExpenseTypeWithMissingRequiredFields() {
            SetExpenseTypeRp _rt = null;
            try {
                SetExpenseTypeRt _req = GetExpenseTypeObject.GetExpenseTypeObjectWithMissingRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetExpenseType(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }
       
        #endregion
        #endregion

        #region Helper Methods
        private int GetSequenceNumber() {
            var _rtn = ShareClient().GetExpenseType(GetExpenseTypeObject.GetAllRecordsObject());
            int seqNo = 0;
            Assert.AreEqual<string>("OK", _rtn.msg);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                seqNo = _rtn.wLst.Max(obj => obj.wSeqNo) + 1;
            } else {
                seqNo = 1;
            }
            return seqNo;
        }

        private bool VerifyInsertedObject(SetExpenseTypeRt saveObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetExpenseType(GetExpenseTypeObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wExpenseCategory == saveObj.pLst[0].wExpenseCategory
                                        && obj.wGiftType == saveObj.pLst[0].wGiftType
                                        && obj.wGiftSubtype == saveObj.pLst[0].wGiftSubtype
                                        && obj.wName == ((saveObj.pLst[0].wName.Length > 50) ? saveObj.pLst[0].wName.Remove(50) : saveObj.pLst[0].wName)
                                        && obj.wCode == ((saveObj.pLst[0].wCode.Length > 30) ? saveObj.pLst[0].wCode.Remove(30) : saveObj.pLst[0].wCode)
                                    && obj.wSeqNo == saveObj.pLst[0].wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetExpenseTypeRt deleteObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetExpenseType(GetExpenseTypeObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wExpenseCategory == deleteObj.pLst[0].wExpenseCategory
                                        && obj.wGiftType == deleteObj.pLst[0].wGiftType
                                        && obj.wGiftSubtype == deleteObj.pLst[0].wGiftSubtype
                                        && obj.wName == ((deleteObj.pLst[0].wName.Length > 50) ? deleteObj.pLst[0].wName.Remove(50) : deleteObj.pLst[0].wName)
                                        && obj.wCode == ((deleteObj.pLst[0].wCode.Length > 30) ? deleteObj.pLst[0].wCode.Remove(30) : deleteObj.pLst[0].wCode)
                                        && obj.wSeqNo == deleteObj.pLst[0].wSeqNo
                                        && obj.wStatus == 'T').Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }
        #endregion
    }
}
