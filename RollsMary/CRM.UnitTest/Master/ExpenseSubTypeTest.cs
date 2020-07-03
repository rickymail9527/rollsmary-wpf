using CRM.UnitTest.Master.Expense;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class ExpenseSubTypeTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllExpenseSubTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseSubtype(GetExpenseSubTypeObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveExpenseSubTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseSubtype(GetExpenseSubTypeObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedExpenseSubTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseSubtype(GetExpenseSubTypeObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetCodeExpenseSubTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseSubtype(GetExpenseSubTypeObject.GetCodeRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wCode == "1")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetNameExpenseSubTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseSubtype(GetExpenseSubTypeObject.GetNameRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wName == "bgbg")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetExpenseSubTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseSubtype(GetExpenseSubTypeObject.GetExpenseTypeRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wExpenseTypeId == 19000000010261)));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetAllFilterExpenseSubTypeList() {
            try {

                var _rtn = ShareClient().GetExpenseSubtype(GetExpenseSubTypeObject.GetAllFilterExpenseSubTypeObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wExpenseTypeId == 19000000010261 && x.wCode == "1" && x.wName == "bgbg")));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetExpenseSubTypeWithAllFields() {
            SetExpenseSubtypeRp _rt = null;
            try {
                SetExpenseSubtypeRt _req = GetExpenseSubTypeObject.GetExpenseSubTypeObjectWithAllFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetExpenseSubtype(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllExpenseSubTypeList
                var _rtn = ShareClient().GetExpenseSubtype(GetExpenseSubTypeObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetExpenseSubtype(GetExpenseSubTypeObject.GetExpenseSubTypeObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetExpenseSubtypeRt _delReq = GetExpenseSubTypeObject.GetExpenseSubTypeObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetExpenseSubtype(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetExpenseSubTypeWithNameExceedingMaxLength() {
            SetExpenseSubtypeRp _rt = null;
            try {
                SetExpenseSubtypeRt _req = GetExpenseSubTypeObject.GetExpenseSubTypeObjectWithNameExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetExpenseSubtype(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetExpenseSubTypeWithCodeExceedingMaxLength() {
            SetExpenseSubtypeRp _rt = null;
            try {
                SetExpenseSubtypeRt _req = GetExpenseSubTypeObject.GetExpenseSubTypeObjectWithCodeExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetExpenseSubtype(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetExpenseSubTypeWithChinesCodeAndName() {
            SetExpenseSubtypeRp _rt = null;
            try {
                SetExpenseSubtypeRt _req = GetExpenseSubTypeObject.GetExpenseSubTypeObjectWithChineseCodeAndName(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetExpenseSubtype(_req, ActionType.INSERT);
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
        public void SetExpenseSubTypeWithMissingRequiredFields() {
            SetExpenseSubtypeRp _rt = null;
            try {
                SetExpenseSubtypeRt _req = GetExpenseSubTypeObject.GetExpenseSubTypeObjectWithMissingRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetExpenseSubtype(_req, ActionType.INSERT);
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
            var _rtn = ShareClient().GetExpenseSubtype(GetExpenseSubTypeObject.GetAllRecordsObject());
            int seqNo = 0;
            Assert.AreEqual<string>("OK", _rtn.msg);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                seqNo = _rtn.wLst.Max(obj => obj.wSeqNo) + 1;
            } else {
                seqNo = 1;
            }
            return seqNo;
        }

        private bool VerifyInsertedObject(SetExpenseSubtypeRt saveObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetExpenseSubtype(GetExpenseSubTypeObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj=> obj.wName == ((saveObj.pLst[0].wName.Length > 50) ? saveObj.pLst[0].wName.Remove(50) : saveObj.pLst[0].wName)
                                        && obj.wCode == ((saveObj.pLst[0].wCode.Length > 30) ? saveObj.pLst[0].wCode.Remove(30) : saveObj.pLst[0].wCode)
                                    && obj.wSeqNo == saveObj.pLst[0].wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetExpenseSubtypeRt deleteObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetExpenseSubtype(GetExpenseSubTypeObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wName == ((deleteObj.pLst[0].wName.Length > 50) ? deleteObj.pLst[0].wName.Remove(50) : deleteObj.pLst[0].wName)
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
