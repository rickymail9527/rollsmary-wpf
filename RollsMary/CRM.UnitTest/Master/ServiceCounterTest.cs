using CRM.UnitTest.Master.ServiceCounter;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class ServiceCounterTest : ServiceBase {

        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllServiceCounterList() {
            try {

                var _rtn = MasterClient().GetServiceCounter(GetServiceCounterObject.GetAllRecordsObject(), "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveServiceCounterList() {
            try {

                var _rtn = MasterClient().GetServiceCounter(GetServiceCounterObject.GetActiveRecordsObject(), "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A'));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedServiceCounterList() {
            try {

                var _rtn = MasterClient().GetServiceCounter(GetServiceCounterObject.GetTerminatedRecordsObject(), "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T'));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetByHotelCodeServiceCounterList() {
            try {
                var _reqObj = GetServiceCounterObject.GetByHotelRecordsObject();
                var _rtn = MasterClient().GetServiceCounter(_reqObj, "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wDefaultHotelCode == _reqObj.pDefaultHotelCode));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetByRegionServiceCounterList() {
            try {
                var _reqObj = GetServiceCounterObject.GetByRegionRecordsObject();
                var _rtn = MasterClient().GetServiceCounter(_reqObj, "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wRegion == _reqObj.pRegion));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetByNameServiceCounterList() {
            try {
                var _reqObj = GetServiceCounterObject.GetByNameRecordsObject();
                var _rtn = MasterClient().GetServiceCounter(_reqObj, "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wName == _reqObj.pName));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetAllFilterServiceCounterList() {
            try {
                var _reqObj = GetServiceCounterObject.GetAllFilterServiceCounterObject();
                var _rtn = MasterClient().GetServiceCounter(_reqObj, "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wName == _reqObj.pName && x.wDefaultHotelCode == _reqObj.pDefaultHotelCode && x.wRegion == _reqObj.pRegion));
            } catch (Exception) {
                throw;
            }
        }


        #endregion

        #region Insert Update Delete

        [TestMethod]
        public void SetServiceCounterWithAllFields() {
            ActionStrCounterRp _rt = null;
            try {
                ActionStrCounterRt _req = GetServiceCounterObject.GetServiceCounterObjectWithAllFields(ActionType.INSERT);
                _req.pResult.pServiceCounterResult.wSeqNo = GetSequenceNumberForServiceCounter();
                _req.pResult.pServiceCounterContacts = GetServiceCounterObject.GetServiceCounterContactsObject();
                foreach (var item in _req.pResult.pServiceCounterContacts) {
                    item.wSeqNo = GetSequenceNumberForServiceCounterContacts();
                }
                
                //Insert
                _rt = MasterClient().ActionServiceCounter(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllServiceCounterList
                var _rtn = MasterClient().GetServiceCounter(GetServiceCounterObject.GetAllRecordsObject(), "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().ActionServiceCounter(GetServiceCounterObject.GetServiceCounterObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionStrCounterRt _delReq = GetServiceCounterObject.GetServiceCounterObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionServiceCounter(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetServiceCounterWithRequiredFields() {
            ActionStrCounterRp _rt = null;
            try {
                ActionStrCounterRt _req = GetServiceCounterObject.GetServiceCounterObjectWithRequiredFields(ActionType.INSERT);
                _req.pResult.pServiceCounterResult.wSeqNo = GetSequenceNumberForServiceCounter();

                //Insert
                _rt = MasterClient().ActionServiceCounter(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllServiceCounterList
                var _rtn = MasterClient().GetServiceCounter(GetServiceCounterObject.GetAllRecordsObject(), "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().ActionServiceCounter(GetServiceCounterObject.GetServiceCounterObjectWithRequiredFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionStrCounterRt _delReq = GetServiceCounterObject.GetServiceCounterObjectWithRequiredFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionServiceCounter(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetServiceCounterWithChinesCodeAndName() {
            ActionStrCounterRp _rt = null;
            try {
                ActionStrCounterRt _req = GetServiceCounterObject.GetServiceCounterObjectWithChinesCodeAndName(ActionType.INSERT);
                _req.pResult.pServiceCounterResult.wSeqNo = GetSequenceNumberForServiceCounter();

                //Insert
                _rt = MasterClient().ActionServiceCounter(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllServiceCounterList
                var _rtn = MasterClient().GetServiceCounter(GetServiceCounterObject.GetAllRecordsObject(), "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().ActionServiceCounter(GetServiceCounterObject.GetServiceCounterObjectWithChinesCodeAndName(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionStrCounterRt _delReq = GetServiceCounterObject.GetServiceCounterObjectWithChinesCodeAndName(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionServiceCounter(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetServiceCounterWithNameExceedingMaxLength() {
            ActionStrCounterRp _rt = null;
            try {
                ActionStrCounterRt _req = GetServiceCounterObject.GetServiceCounterObjectWithNameExceedingMaxLength(ActionType.INSERT);
                _req.pResult.pServiceCounterResult.wSeqNo = GetSequenceNumberForServiceCounter();

                //Insert
                _rt = MasterClient().ActionServiceCounter(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllServiceCounterList
                var _rtn = MasterClient().GetServiceCounter(GetServiceCounterObject.GetAllRecordsObject(), "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().ActionServiceCounter(GetServiceCounterObject.GetServiceCounterObjectWithNameExceedingMaxLength(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionStrCounterRt _delReq = GetServiceCounterObject.GetServiceCounterObjectWithNameExceedingMaxLength(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionServiceCounter(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetServiceCounterWithCodeExceedingMaxLength() {
            ActionStrCounterRp _rt = null;
            try {
                ActionStrCounterRt _req = GetServiceCounterObject.GetServiceCounterObjectWithCodeExceedingMaxLength(ActionType.INSERT);
                _req.pResult.pServiceCounterResult.wSeqNo = GetSequenceNumberForServiceCounter();

                //Insert
                _rt = MasterClient().ActionServiceCounter(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllServiceCounterList
                var _rtn = MasterClient().GetServiceCounter(GetServiceCounterObject.GetAllRecordsObject(), "en-GB");
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().ActionServiceCounter(GetServiceCounterObject.GetServiceCounterObjectWithCodeExceedingMaxLength(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionStrCounterRt _delReq = GetServiceCounterObject.GetServiceCounterObjectWithCodeExceedingMaxLength(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionServiceCounter(_delReq, ActionType.DELETE);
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
        public void SetServiceCounterWithMissingRequiredFields() {
            ActionStrCounterRp _rt = null;
            try {
                ActionStrCounterRt _req = GetServiceCounterObject.GetServiceCounterObjectWithMissingRequiredFields(ActionType.INSERT);
                _req.pResult.pServiceCounterResult.wSeqNo = GetSequenceNumberForServiceCounter();

                //Insert
                _rt = MasterClient().ActionServiceCounter(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg,"Some of the required field is missing.");
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Helper Methods
        private bool VerifyInsertedObject(ActionStrCounterRt saveObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetServiceCounter(GetServiceCounterObject.GetAllRecordsObject(),"en-GB");
           
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                var compareObj = _rtn.wLst.Where(
                                        obj => obj.wCode == ((saveObj.pResult.pServiceCounterResult.wCode.Length > 20) ? saveObj.pResult.pServiceCounterResult.wCode.Remove(20) : saveObj.pResult.pServiceCounterResult.wCode)
                                    && obj.wSeqNo == saveObj.pResult.pServiceCounterResult.wSeqNo
                                    && obj.wName == ((saveObj.pResult.pServiceCounterResult.wName.Length > 20) ? saveObj.pResult.pServiceCounterResult.wName.Remove(20) : saveObj.pResult.pServiceCounterResult.wName)).FirstOrDefault();

                GetServiceCounterContactRt _rt = new GetServiceCounterContactRt() {
                    wSeriverCounterRid = compareObj.RowID
                };
                var _rtnContact = MasterClient().GetServiceCounterContact(_rt,"en-GB");
                if (saveObj.pResult.pServiceCounterContacts != null)
                    isSuccess = (compareObj.wRecordCount > 0 && (_rtnContact.wRecordCount == saveObj.pResult.pServiceCounterContacts.Count())) ? true : false;
                else
                    isSuccess = compareObj.wRecordCount > 0;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(ActionStrCounterRt deleteObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetServiceCounter(GetServiceCounterObject.GetAllRecordsObject(), "en-GB");

            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                var compareObj = _rtn.wLst.Where(
                                        obj => obj.wCode == ((deleteObj.pResult.pServiceCounterResult.wCode.Length > 20) ? deleteObj.pResult.pServiceCounterResult.wCode.Remove(20) : deleteObj.pResult.pServiceCounterResult.wCode)
                                    && obj.wSeqNo == deleteObj.pResult.pServiceCounterResult.wSeqNo
                                    && obj.wName == ((deleteObj.pResult.pServiceCounterResult.wName.Length > 20) ? deleteObj.pResult.pServiceCounterResult.wName.Remove(20) : deleteObj.pResult.pServiceCounterResult.wName)
                                    && obj.wStatus == 'T').FirstOrDefault();

                isSuccess = (compareObj.wRecordCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private int GetSequenceNumberForServiceCounter() {
            var _rtn = MasterClient().GetServiceCounter(GetServiceCounterObject.GetAllRecordsObject(),"en-GB");
            int seqNo = 0;
            Assert.AreEqual<string>("OK", _rtn.msg);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                seqNo = _rtn.wLst.Max(obj => obj.wSeqNo) + 1;
            } else {
                seqNo = 1;
            }
            return seqNo;
        }

        private int GetSequenceNumberForServiceCounterContacts() {
            var _rtn = MasterClient().GetServiceCounterContact(GetServiceCounterObject.GetAllRecordsObjectForServiceCounterContact(), "en-GB");
            int seqNo = 0;
            Assert.AreEqual<string>("OK", _rtn.msg);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                seqNo = _rtn.wLst.Max(obj => obj.wSeqNo) + 1;
            } else {
                seqNo = 1;
            }
            return seqNo;
        }
        #endregion

    }

}

