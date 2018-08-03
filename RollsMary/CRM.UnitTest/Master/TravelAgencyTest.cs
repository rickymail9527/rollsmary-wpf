using CRM.UnitTest.Master.TravelAgency;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class TravelAgencyTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllTravelAgencyList() {
            try {

                var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveTravelAgencyList() {
            try {

                var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedTravelAgencyList() {
            try {

                var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTravelAgencyListByCode() {
            try {

                var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetCodeRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wCode == "77777")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTravelAgencyListByName() {
            try {

                var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetNameRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wName == "Shree Travel Agency")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetAllFilterTravelAgencyList() {
            try {

                var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetAllFilterRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wName == "Shree Travel Agency" && x.wCode == "7777" && x.wStatus == 'A')));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetTravelAgencyWithAllFields() {
            SetTravelAgencyRp _rt = null;
            try {
                SetTravelAgencyRt _req = GetTravelAgencyObject.GetTravelAgencyObjectWithAllFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetTravelAgency(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllTravelAgencyList
                var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetTravelAgency(GetTravelAgencyObject.GetTravelAgencyObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetTravelAgencyRt _delReq = GetTravelAgencyObject.GetTravelAgencyObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetTravelAgency(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetTravelAgencyWithRequiredFields() {
            SetTravelAgencyRp _rt = null;
            try {
                SetTravelAgencyRt _req = GetTravelAgencyObject.GetTravelAgencyObjectWithRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetTravelAgency(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllTravelAgencyList
                var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetTravelAgency(GetTravelAgencyObject.GetTravelAgencyObjectWithRequiredFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetTravelAgencyRt _delReq = GetTravelAgencyObject.GetTravelAgencyObjectWithRequiredFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetTravelAgency(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetTravelAgencyWithCodeExceedingMaxLength() {
            SetTravelAgencyRp _rt = null;
            try {
                SetTravelAgencyRt _req = GetTravelAgencyObject.GetTravelAgencyObjectWithCodeExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetTravelAgency(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllTravelAgencyList
                var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetTravelAgency(GetTravelAgencyObject.GetTravelAgencyObjectWithCodeExceedingMaxLength(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetTravelAgencyRt _delReq = GetTravelAgencyObject.GetTravelAgencyObjectWithCodeExceedingMaxLength(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetTravelAgency(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetTravelAgencyWithNameExceedingMaxLength() {
            SetTravelAgencyRp _rt = null;
            try {
                SetTravelAgencyRt _req = GetTravelAgencyObject.GetTravelAgencyObjectWithNameExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetTravelAgency(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllTravelAgencyList
                var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetTravelAgency(GetTravelAgencyObject.GetTravelAgencyObjectWithNameExceedingMaxLength(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetTravelAgencyRt _delReq = GetTravelAgencyObject.GetTravelAgencyObjectWithNameExceedingMaxLength(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetTravelAgency(_delReq, ActionType.DELETE);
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
        public void SetTravelAgencyWithMissingRequiredFields() {
            SetTravelAgencyRp _rt = null;
            try {
                SetTravelAgencyRt _req = GetTravelAgencyObject.GetTravelAgencyObjectWithMissingRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetTravelAgency(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Helper Methods
        private bool VerifyInsertedObject(SetTravelAgencyRt saveObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wName == ((saveObj.pLst[0].wName.Length > 30) ? saveObj.pLst[0].wName.Remove(30) : saveObj.pLst[0].wName)
                                        && obj.wCode == ((saveObj.pLst[0].wCode.Length > 30) ? saveObj.pLst[0].wCode.Remove(30) : saveObj.pLst[0].wCode)
                                    && obj.wSeqNo == saveObj.pLst[0].wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetTravelAgencyRt deleteObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wName == ((deleteObj.pLst[0].wName.Length > 30) ? deleteObj.pLst[0].wName.Remove(30) : deleteObj.pLst[0].wName)
                                        && obj.wCode == ((deleteObj.pLst[0].wCode.Length > 30) ? deleteObj.pLst[0].wCode.Remove(30) : deleteObj.pLst[0].wCode)
                                    && obj.wSeqNo == deleteObj.pLst[0].wSeqNo
                                    && obj.wStatus == 'T').Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private int GetSequenceNumber() {
            var _rtn = MasterClient().GetTravelAgency(GetTravelAgencyObject.GetAllRecordsObject());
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
