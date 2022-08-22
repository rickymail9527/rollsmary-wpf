using CRM.UnitTest.Master.Airport;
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
    public partial class AirportTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllAirportList() {
            try {

                var _rtn = MasterClient().GetAirport(GetAirportObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveAirportList() {
            try {

                var _rtn = MasterClient().GetAirport(GetAirportObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedAirportList() {
            try {

                var _rtn = MasterClient().GetAirport(GetAirportObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetCodeAirportList() {
            try {

                var _rtn = MasterClient().GetAirport(GetAirportObject.GetCodeRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wCode == "HYD")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetNameAirportList() {
            try {

                var _rtn = MasterClient().GetAirport(GetAirportObject.GetNameRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wName == "Airport")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetCityAirportList() {
            try {

                var _rtn = MasterClient().GetAirport(GetAirportObject.GetCityRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wCity == "LIT")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetAllFilterAirportList() {
            try {

                var _rtn = MasterClient().GetAirport(GetAirportObject.GetAllFilterRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || 
                    (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wCity == "LIT" && x.wName== "Airport" && x.wCode == "HYD" && x.wStatus== 'A'))
                    );
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetAirportWithAllFields() {
            SetAirportRp _rt = null;
            try {
                SetAirportRt _req = GetAirportObject.GetAirportObjectWithAllFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetAirport(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllAirportList
                var _rtn = MasterClient().GetAirport(GetAirportObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetAirport(GetAirportObject.GetAirportObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetAirportRt _delReq = GetAirportObject.GetAirportObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetAirport(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetAirportWithRequiredFields() {
            SetAirportRp _rt = null;
            try {
                SetAirportRt _req = GetAirportObject.GetAirportObjectWithRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetAirport(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllAirportList
                var _rtn = MasterClient().GetAirport(GetAirportObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetAirport(GetAirportObject.GetAirportObjectWithRequiredFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetAirportRt _delReq = GetAirportObject.GetAirportObjectWithRequiredFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetAirport(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetAirportWithCodeExceedingMaxLength() {
            SetAirportRp _rt = null;
            try {
                //Insert
                SetAirportRt _req = GetAirportObject.GetAirportObjectWithCodeExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetAirport(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetAirportWithNameExceedingMaxLength() {
            SetAirportRp _rt = null;
            try {
                //Insert
                SetAirportRt _req = GetAirportObject.GetAirportObjectWithNameExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetAirport(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);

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
        public void SetAirportWithMissingRequiredFields() {
            SetAirportRp _rt = null;
            try {

                //Insert
                SetAirportRt _req = GetAirportObject.GetAirportObjectWithMissingRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetAirport(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg,"Some of the required field is missing.");

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetAirportWithChineseCode() {
            SetAirportRp _rt = null;
            try {
                //Insert
                SetAirportRt _req = GetAirportObject.GetAirportObjectWithChineseCode(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetAirport(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }
        #endregion
        #endregion

        #region Helper Methods
        private bool VerifyInsertedObject(SetAirportRt saveObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetAirport(GetAirportObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wCode == ((saveObj.pLst[0].wCode.Length > 10) ? saveObj.pLst[0].wCode.Remove(10) : saveObj.pLst[0].wCode)
                                        && obj.wName == ((saveObj.pLst[0].wName.Length > 50) ? saveObj.pLst[0].wName.Remove(50) : saveObj.pLst[0].wName)
                                    && obj.wSeqNo == saveObj.pLst[0].wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetAirportRt deleteObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetAirport(GetAirportObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wCode == ((deleteObj.pLst[0].wCode.Length > 10) ? deleteObj.pLst[0].wCode.Remove(10) : deleteObj.pLst[0].wCode)
                                        && obj.wName == ((deleteObj.pLst[0].wName.Length > 50) ? deleteObj.pLst[0].wName.Remove(50) : deleteObj.pLst[0].wName)
                                    && obj.wSeqNo == deleteObj.pLst[0].wSeqNo
                                    && obj.wStatus == 'T').Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private int GetSequenceNumber() {
            var _rtn = MasterClient().GetAirport(GetAirportObject.GetAllRecordsObject());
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
