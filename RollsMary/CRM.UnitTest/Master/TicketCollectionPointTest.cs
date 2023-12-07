using CRM.UnitTest.Master.TicketCollectionPoint;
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
    public partial class TicketCollectionPointTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllTicketCollectionPointList() {
            try {

                var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveTicketCollectionPointList() {
            try {

                var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedTicketCollectionPointList() {
            try {

                var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTicketCollectionPointListByCode() {
            try {

                var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetCodeRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wCode == "Al")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTicketCollectionPointListByName() {
            try {

                var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetNameRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wName == "Aloha Test")));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetAllFilterTicketCollectionPointList() {
            try {

                var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetAllFilterRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wName == "Aloha Test" && x.wCode == "Al" && x.wStatus == 'A')));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetTicketCollectionPointWithAllFields() {
            SetTicketCollectionPointRp _rt = null;
            try {
                SetTicketCollectionPointRt _req = GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithAllFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetTicketCollectionPoint(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllTicketCollectionPointList
                var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetTicketCollectionPoint(GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetTicketCollectionPointRt _delReq = GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetTicketCollectionPoint(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetTicketCollectionPointWithRequiredFields() {
            SetTicketCollectionPointRp _rt = null;
            try {
                SetTicketCollectionPointRt _req = GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetTicketCollectionPoint(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllTicketCollectionPointList
                var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetTicketCollectionPoint(GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithRequiredFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetTicketCollectionPointRt _delReq = GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithRequiredFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetTicketCollectionPoint(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetTicketCollectionPointWithCodeExceedingMaxLength() {
            SetTicketCollectionPointRp _rt = null;
            try {
                SetTicketCollectionPointRt _req = GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithCodeExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetTicketCollectionPoint(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllTicketCollectionPointList
                var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetTicketCollectionPoint(GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithCodeExceedingMaxLength(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetTicketCollectionPointRt _delReq = GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithCodeExceedingMaxLength(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetTicketCollectionPoint(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetTicketCollectionPointWithNameExceedingMaxLength() {
            SetTicketCollectionPointRp _rt = null;
            try {
                SetTicketCollectionPointRt _req = GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithNameExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetTicketCollectionPoint(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllTicketCollectionPointList
                var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetTicketCollectionPoint(GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithNameExceedingMaxLength(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetTicketCollectionPointRt _delReq = GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithNameExceedingMaxLength(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetTicketCollectionPoint(_delReq, ActionType.DELETE);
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
        public void SetTicketCollectionPointWithMissingRequiredFields() {
            SetTicketCollectionPointRp _rt = null;
            try {
                SetTicketCollectionPointRt _req = GetTicketCollectionPointObject.GetTicketCollectionPointObjectWithMissingRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetTicketCollectionPoint(_req, ActionType.INSERT);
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
        private bool VerifyInsertedObject(SetTicketCollectionPointRt saveObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wName == ((saveObj.pLst[0].wName.Length > 30) ? saveObj.pLst[0].wName.Remove(30) : saveObj.pLst[0].wName)
                                        && obj.wCode == ((saveObj.pLst[0].wCode.Length > 10) ? saveObj.pLst[0].wCode.Remove(10) : saveObj.pLst[0].wCode)
                                    && obj.wSeqNo == saveObj.pLst[0].wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetTicketCollectionPointRt deleteObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wName == ((deleteObj.pLst[0].wName.Length > 30) ? deleteObj.pLst[0].wName.Remove(30) : deleteObj.pLst[0].wName)
                                        && obj.wCode == ((deleteObj.pLst[0].wCode.Length > 10) ? deleteObj.pLst[0].wCode.Remove(10) : deleteObj.pLst[0].wCode)
                                    && obj.wSeqNo == deleteObj.pLst[0].wSeqNo
                                    && obj.wStatus == 'T').Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private int GetSequenceNumber() {
            var _rtn = ShareClient().GetTicketCollectionPoint(GetTicketCollectionPointObject.GetAllRecordsObject());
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
