using CRM.UnitTest.Master.Hotel;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class HotelRoomNameSettingTest : ServiceBase {

        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllHotelRoomList() {
            try {

                var _rtn = ShareClient().GetHotelRoom(GetHotelRoomNameSettingObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveHotelRoomList() {
            try {

                var _rtn = ShareClient().GetHotelRoom(GetHotelRoomNameSettingObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A'));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedHotelRoomList() {
            try {

                var _rtn = ShareClient().GetHotelRoom(GetHotelRoomNameSettingObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T'));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetHotelRoomWithAllFields() {
            SetHotelRoomRp _rt = null;
            try {

                //Insert
                SetHotelRoomRt _req = GetHotelRoomNameSettingObject.GetHotelRoomObjectWithAllFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetHotelRoom(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllHotelRoomList
                var _rtn = ShareClient().GetHotelRoom(GetHotelRoomNameSettingObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetHotelRoom(GetHotelRoomNameSettingObject.GetHotelRoomObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetHotelRoomRt _delReq = GetHotelRoomNameSettingObject.GetHotelRoomObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetHotelRoom(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetHotelRoomWithRequiredFields() {
            SetHotelRoomRp _rt = null;
            try {

                //Insert
                SetHotelRoomRt _req = GetHotelRoomNameSettingObject.GetHotelRoomObjectWithRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetHotelRoom(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllHotelRoomList
                var _rtn = ShareClient().GetHotelRoom(GetHotelRoomNameSettingObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetHotelRoom(GetHotelRoomNameSettingObject.GetHotelRoomObjectWithRequiredFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetHotelRoomRt _delReq = GetHotelRoomNameSettingObject.GetHotelRoomObjectWithRequiredFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetHotelRoom(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetHotelRoomWithCodeExceedingMaxLength() {
            SetHotelRoomRp _rt = null;
            try {
                //Insert
                SetHotelRoomRt _req = GetHotelRoomNameSettingObject.GetHotelRoomObjectWithCodeExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetHotelRoom(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetHotelRoomWithNameExceedingMaxLength() {
            SetHotelRoomRp _rt = null;
            try {

                //Insert
                SetHotelRoomRt _req = GetHotelRoomNameSettingObject.GetHotelRoomObjectWithNameExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetHotelRoom(_req, ActionType.INSERT);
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
        public void SetHotelRoomWithMissingRequiredFields() {
            SetHotelRoomRp _rt = null;
            try {

                //Insert
                SetHotelRoomRt _req = GetHotelRoomNameSettingObject.GetHotelRoomObjectWithMissingRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetHotelRoom(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetHotelRoomWithChineseCode() {
            SetHotelRoomRp _rt = null;
            try {
                //Insert
                SetHotelRoomRt _req = GetHotelRoomNameSettingObject.GetHotelRoomObjectWithChineseCode(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetHotelRoom(_req, ActionType.INSERT);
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
        private bool VerifyInsertedObject(SetHotelRoomRt saveObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetHotelRoom(GetHotelRoomNameSettingObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wCode == ((saveObj.pLst[0].wCode.Length > 30) ? saveObj.pLst[0].wCode.Remove(30) : saveObj.pLst[0].wCode)
                                    && obj.wSeqNo == saveObj.pLst[0].wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetHotelRoomRt deleteObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetHotelRoom(GetHotelRoomNameSettingObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wCode == ((deleteObj.pLst[0].wCode.Length > 30) ? deleteObj.pLst[0].wCode.Remove(30) : deleteObj.pLst[0].wCode)
                                    && obj.wSeqNo == deleteObj.pLst[0].wSeqNo
                                    && obj.wStatus == 'T').Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private int GetSequenceNumber() {
            var _rtn = ShareClient().GetHotelRoom(GetHotelRoomNameSettingObject.GetAllRecordsObject());
            int seqNo = 0;
            Assert.AreEqual<string>("OK", _rtn.msg);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                seqNo = _rtn.wLst.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
            } else {
                seqNo = 1;
            }
            return seqNo;
        }
        #endregion

    }
}
