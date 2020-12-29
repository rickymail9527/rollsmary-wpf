using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master.Hotel {
    [TestClass]
    public partial class RoomAllotmentNameTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllRoomAllotmentList() {
            try {

                var _rtn = ShareClient().GetRoomAllotment(GetRoomAllotmentNameObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveRoomAllotmentList() {
            try {

                var _rtn = ShareClient().GetRoomAllotment(GetRoomAllotmentNameObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A'));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedRoomAllotmentList() {
            try {

                var _rtn = ShareClient().GetRoomAllotment(GetRoomAllotmentNameObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T'));
            } catch (Exception) {
                throw;
            }
        }

        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetRoomAllotmentNameWithAllFields() {
            ActionRoomAllotRp _rt = null;
            try {
                ActionRoomAllotRt _req = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithAllFields(ActionType.INSERT);
                _req.pResult.pRoomAllotmentResult.wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().ActionRoomAllotment(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllRoomAllotmentList
                var _rtn = ShareClient().GetRoomAllotment(GetRoomAllotmentNameObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().ActionRoomAllotment(GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionRoomAllotRt _delReq = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionRoomAllotment(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetRoomAllotmentNameWithRequiredFields() {
            ActionRoomAllotRp _rt = null;
            try {
                ActionRoomAllotRt _req = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithRequiredFields(ActionType.INSERT);
                _req.pResult.pRoomAllotmentResult.wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().ActionRoomAllotment(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllRoomAllotmentList
                var _rtn = ShareClient().GetRoomAllotment(GetRoomAllotmentNameObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().ActionRoomAllotment(GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithRequiredFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionRoomAllotRt _delReq = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithRequiredFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionRoomAllotment(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetRoomAllotmentNameWithCodeExceedingMaxLength() {
            ActionRoomAllotRp _rt = null;
            try {
                ActionRoomAllotRt _req = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithCodeExceedingMaxLength(ActionType.INSERT);
                _req.pResult.pRoomAllotmentResult.wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().ActionRoomAllotment(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetRoomAllotmentNameWithNameExceedingMaxLength() {
            ActionRoomAllotRp _rt = null;
            try {
                ActionRoomAllotRt _req = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithNameExceedingMaxLength(ActionType.INSERT);
                _req.pResult.pRoomAllotmentResult.wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().ActionRoomAllotment(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetRoomAllotmentNameWithAllFieldsAndServiceCounter() {
            ActionRoomAllotRp _rt = null;
            try {
                ActionRoomAllotRt _req = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithAllFields(ActionType.INSERT);
                _req.pResult.pRoomAllotmentResult.wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().ActionRoomAllotment(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllRoomAllotmentList
                var _rtn = ShareClient().GetRoomAllotment(GetRoomAllotmentNameObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                var mAllotmentGroupRid = _rtn.wLst[_rtn.wLst.Length - 1].RowID;

                //Update
                ActionRoomAllotRt _updReq = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]);
                GetServiceCounterResult[] arrServiceCounter = GetServiceCounterList();

                SetServiceCounterAllotmentResult[] _scrt = new SetServiceCounterAllotmentResult[arrServiceCounter.Length];
                if (arrServiceCounter.Length > 0) {
                    for (int i = 0; i < arrServiceCounter.Length; i++) {
                        _scrt[i] = new SetServiceCounterAllotmentResult();
                        _scrt[i].RowID = 0;
                        _scrt[i].wCounterRid = arrServiceCounter[i].RowID;
                        _scrt[i].wStatus = 'A';
                        _scrt[i].wCrtBy = 1;
                        _scrt[i].wCrtDt = DateTime.Now;
                        _scrt[i].wUpdBy = 1;
                        _scrt[i].wUpdDt = DateTime.Now;
                    }
                }

                _updReq.pResult.pServiceCounterAllotmentResult = _scrt;
                _rt = MasterClient().ActionRoomAllotment(_updReq, ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionRoomAllotRt _delReq = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionRoomAllotment(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

                //Delete Service Counter Allotment
                GetRoomAllotmentServiceCounterResult[] _scRes = LoadServiceCounterData(mAllotmentGroupRid);
                SetServiceCounterAllotmentResult[] _scDelRt = new SetServiceCounterAllotmentResult[_scRes.Length - 1];
                if (_scrt.Length > 0) {
                    for (int i = 0; i < _scRes.Length - 1; i++) {
                        _scDelRt[i] = new SetServiceCounterAllotmentResult();
                        _scDelRt[i].RowID = _scRes[i].RowID;
                        _scDelRt[i].wCounterRid = _scRes[i].wCounterRid;
                        _scDelRt[i].wStatus = 'A';
                        _scDelRt[i].wCrtBy = _scRes[i].wCrtBy;
                        _scDelRt[i].wCrtDt = _scRes[i].wCrtDt;
                        _scDelRt[i].wUpdBy = 1;
                        _scDelRt[i].wUpdDt = DateTime.Now;
                    }
                }

                ActionRoomAllotRt _delSCReq = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _delSCReq.pResult.pServiceCounterAllotmentResult = _scDelRt;
                _rt = MasterClient().ActionRoomAllotment(_delSCReq, ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

            } catch (Exception) {
                throw;
            }
        }
        #endregion
        #endregion

        #region Negative Scenarios
        #region Insert
        [TestMethod]
        public void SetRoomAllotmentNameWithMissingRequiredFields() {
            ActionRoomAllotRp _rt = null;
            try {
                ActionRoomAllotRt _req = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithMissingRequiredFields(ActionType.INSERT);
                _req.pResult.pRoomAllotmentResult.wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().ActionRoomAllotment(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetRoomAllotmentNameWithWithChineseCode() {
            ActionRoomAllotRp _rt = null;
            try {
                ActionRoomAllotRt _req = GetRoomAllotmentNameObject.GetRoomAllotmentNameObjectWithChineseCode(ActionType.INSERT);
                _req.pResult.pRoomAllotmentResult.wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().ActionRoomAllotment(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }
        #endregion
        #endregion

        #region Helper Methods
        private bool VerifyInsertedObject(ActionRoomAllotRt saveObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetRoomAllotment(GetRoomAllotmentNameObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wCode == ((saveObj.pResult.pRoomAllotmentResult.wCode.Length > 30) ? saveObj.pResult.pRoomAllotmentResult.wCode.Remove(30) : saveObj.pResult.pRoomAllotmentResult.wCode)
                                    && obj.wSeqNo == saveObj.pResult.pRoomAllotmentResult.wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(ActionRoomAllotRt deleteObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetRoomAllotment(GetRoomAllotmentNameObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wCode == ((deleteObj.pResult.pRoomAllotmentResult.wCode.Length > 30) ? deleteObj.pResult.pRoomAllotmentResult.wCode.Remove(30) : deleteObj.pResult.pRoomAllotmentResult.wCode)
                                    && obj.wSeqNo == deleteObj.pResult.pRoomAllotmentResult.wSeqNo
                                    && obj.wStatus == 'T').Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private int GetSequenceNumber() {
            var _rtn = ShareClient().GetRoomAllotment(GetRoomAllotmentNameObject.GetAllRecordsObject());
            int seqNo = 0;
            Assert.AreEqual<string>("OK", _rtn.msg);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                seqNo = _rtn.wLst.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
            } else {
                seqNo = 1;
            }
            return seqNo;
        }

        private GetServiceCounterResult[] GetServiceCounterList() {
            GetServiceCounterResult[] _lst = null;
            GetServiceCounterRp _u = MasterClient().GetServiceCounter(GetRoomAllotmentNameObject.GetServiceCounterObject(), "en-GB");
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    _lst = _u.wLst;
                }
            }
            return _lst;
        }

        private GetRoomAllotmentServiceCounterResult[] LoadServiceCounterData(long lpRoomAllotmentNameRid) {
            GetRoomAllotmentServiceCounterResult[] _lst = null;
            GetRoomAllotmentServiceCounterRp _u = MasterClient().GetRoomAllotmentServiceCounter(new GetRoomAllotmentServiceCounterRt {
                pRoomAllotmentNameRid = lpRoomAllotmentNameRid
            });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                _lst = _u.wLst;
            }
            return _lst;
        }
        #endregion
    }
}
