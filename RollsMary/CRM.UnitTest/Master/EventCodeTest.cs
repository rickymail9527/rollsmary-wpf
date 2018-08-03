using CRM.UnitTest.Master.EventCode;
using CRM.UnitTest.Master.Hotel;
using CRM.UnitTest.Master.Spa;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class EventCodeTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllEventCodeList() {
            try {

                var _rtn = MasterClient().GetEventCode(GetEventCodeObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveEventCodeList() {
            try {

                var _rtn = MasterClient().GetEventCode(GetEventCodeObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedEventCodeList() {
            try {

                var _rtn = MasterClient().GetEventCode(GetEventCodeObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T')));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetEventCodeDetailWithAllFields() {
            SetEventCodeRp _rt = null;
            try {
                SetEventCodeRt _req = GetEventCodeObject.GetEventCodeDetailObjectWithAllFields(ActionType.INSERT);
                //Insert
                _rt = MasterClient().SetEventCode(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllEventCodeList
                var _rtn = MasterClient().GetEventCode(GetEventCodeObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);

                //Update
                _rt = MasterClient().SetEventCode(GetEventCodeObject.GetEventCodeDetailObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Delete
                SetEventCodeRt _delReq = GetEventCodeObject.GetEventCodeDetailObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetEventCode(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetEventCodeDetailWithRequiredFields() {
            SetEventCodeRp _rt = null;
            try {
                SetEventCodeRt _req = GetEventCodeObject.GetEventCodeDetailObjectWithRequiredFields(ActionType.INSERT);

                //Insert
                _rt = MasterClient().SetEventCode(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllSpaList
                var _rtn = MasterClient().GetEventCode(GetEventCodeObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);

                //Update
                _rt = MasterClient().SetEventCode(GetEventCodeObject.GetEventCodeDetailObjectWithRequiredFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Delete
                SetEventCodeRt _delReq = GetEventCodeObject.GetEventCodeDetailObjectWithRequiredFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetEventCode(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetEventCodeDetailWithCNameExceedingMaxLength() {
            SetEventCodeRp _rt = null;
            try {
                SetEventCodeRt _req = GetEventCodeObject.GetEventCodeDetailObjectWithCNameExceedingMaxLength(ActionType.INSERT);
                //Insert
                _rt = MasterClient().SetEventCode(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllSpaList
                var _rtn = MasterClient().GetEventCode(GetEventCodeObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);

                //Update
                _rt = MasterClient().SetEventCode(GetEventCodeObject.GetEventCodeDetailObjectWithCNameExceedingMaxLength(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Delete
                SetEventCodeRt _delReq = GetEventCodeObject.GetEventCodeDetailObjectWithCNameExceedingMaxLength(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetEventCode(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetEventCodeDetailWithRemarkExceedingMaxLength() {
            SetEventCodeRp _rt = null;
            try {
                SetEventCodeRt _req = GetEventCodeObject.GetEventCodeDetailObjectWithRemarkExceedingMaxLength(ActionType.INSERT);
                //Insert
                _rt = MasterClient().SetEventCode(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllSpaList
                var _rtn = MasterClient().GetEventCode(GetEventCodeObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);

                //Update
                _rt = MasterClient().SetEventCode(GetEventCodeObject.GetEventCodeDetailObjectWithRemarkExceedingMaxLength(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Delete
                SetEventCodeRt _delReq = GetEventCodeObject.GetEventCodeDetailObjectWithRemarkExceedingMaxLength(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetEventCode(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }
        #endregion
        #endregion

        #region Negative Scenarios
        [TestMethod]
        public void SetEventCodeDetailWithMissingRequiredField() {
            SetEventCodeRp _rt = null;
            try {
                SetEventCodeRt _req = GetEventCodeObject.GetEventCodeDetailObjectWithMissingRequiredField(ActionType.INSERT);
                //Insert
                _rt = MasterClient().SetEventCode(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg, "Some of the required field is missing.");
                //Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                //Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Helper Methods
        private bool VerifyInsertedObject(SetEventCodeRt saveObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetEventCode(GetEventCodeObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wEventCode == ((saveObj.pLst[0].wEventCode.Length > 30) ? saveObj.pLst[0].wEventCode.Remove(30) : saveObj.pLst[0].wEventCode)).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetEventCodeRt deleteObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetEventCode(GetEventCodeObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wEventCode == ((deleteObj.pLst[0].wEventCode.Length > 30) ? deleteObj.pLst[0].wEventCode.Remove(20) : deleteObj.pLst[0].wEventCode)
                                    && obj.wStatus == 'T').Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }
        #endregion
    }
}
