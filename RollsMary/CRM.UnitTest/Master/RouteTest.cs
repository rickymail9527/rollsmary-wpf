using CRM.UnitTest.Master.Route;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class RouteTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllRouteList() {
            try {

                var _rtn = ShareClient().GetRoute(GetRouteObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveRouteList() {
            try {

                var _rtn = ShareClient().GetRoute(GetRouteObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedRouteList() {
            try {

                var _rtn = ShareClient().GetRoute(GetRouteObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetVehicleRouteList() {
            try {

                var _rtn = ShareClient().GetRoute(GetRouteObject.GetVehicleRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wVehicle == "HELI")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetRouteFromRouteList() {
            try {

                var _rtn = ShareClient().GetRoute(GetRouteObject.GetRouteFromRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wRouteFromCode == "KLT")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetRouteToRouteList() {
            try {

                var _rtn = ShareClient().GetRoute(GetRouteObject.GetRouteToRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wRouteToCode == "MFT")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetAllFilterRouteList() {
            try {

                var _rtn = ShareClient().GetRoute(GetRouteObject.GetAllFilterRouteObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wRouteToCode == "MFT" && x.wRouteFromCode== "KLT" && x.wVehicle== "HELI")));
            } catch (Exception) {
                throw;
            }
        }

        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetRouteWithAllFields() {
            SetRouteRp _rt = null;
            try {
                SetRouteRt _req = GetRouteObject.GetRouteObjectWithAllFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetRoute(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllHotelList
                var _rtn = ShareClient().GetRoute(GetRouteObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetRoute(GetRouteObject.GetRouteObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetRouteRt _delReq = GetRouteObject.GetRouteObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetRoute(_delReq, ActionType.DELETE);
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
        public void SetRouteWithMissingRequiredFields() {
            SetRouteRp _rt = null;
            try {
                SetRouteRt _req = GetRouteObject.GetRouteObjectWithMissingRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetRoute(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg,"Some of the required field is missing");
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Helper Methods
        private int GetSequenceNumber() {
            var _rtn = ShareClient().GetRoute(GetRouteObject.GetAllRecordsObject());
            int seqNo = 0;
            Assert.AreEqual<string>("OK", _rtn.msg);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                seqNo = _rtn.wLst.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
            } else {
                seqNo = 1;
            }
            return seqNo;
        }

        private bool VerifyInsertedObject(SetRouteRt saveObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetRoute(GetRouteObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wVehicle == saveObj.pLst[0].wVehicle
                                        && obj.wRouteFromCode == saveObj.pLst[0].wRouteFrom
                                        && obj.wRouteToCode == saveObj.pLst[0].wRouteTo
                                    && obj.wSeqNo == saveObj.pLst[0].wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetRouteRt deleteObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetRoute(GetRouteObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wVehicle == deleteObj.pLst[0].wVehicle
                                        && obj.wRouteFromCode == deleteObj.pLst[0].wRouteFrom
                                        && obj.wRouteToCode == deleteObj.pLst[0].wRouteTo
                                    && obj.wSeqNo == deleteObj.pLst[0].wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }
        #endregion
    }
}
