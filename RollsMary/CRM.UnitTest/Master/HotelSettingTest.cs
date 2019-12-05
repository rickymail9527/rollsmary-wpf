using CRM.UnitTest.Master.Hotel;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class HotelSettingTest : ServiceBase {

        #region Positive Scenarios
            #region Filters
        [TestMethod]
        public void GetAllHotelList() {
            try {

                var _rtn = ShareClient().GetHotel(GetHotelSettingObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveHotelList() {
            try {

                var _rtn = ShareClient().GetHotel(GetHotelSettingObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A'));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedHotelList() {
            try {

                var _rtn = ShareClient().GetHotel(GetHotelSettingObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T'));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

            #region Insert Update Delete
        [TestMethod]
        public void SetHotelWithAllFields() {
            SetHotelRp _rt = null;
            try {
                SetHotelRt _req = GetHotelSettingObject.GetHotelObjectWithAllFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetHotel(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);
               
                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllHotelList
                var _rtn = ShareClient().GetHotel(GetHotelSettingObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetHotel(GetHotelSettingObject.GetHotelObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetHotelRt _delReq = GetHotelSettingObject.GetHotelObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetHotel(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw ;
            }
        }

        [TestMethod]
        public void SetHotelWithRequiredFields() {
            SetHotelRp _rt = null;
            try {

                SetHotelRt _req = GetHotelSettingObject.GetHotelObjectWithRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                //Insert
                _rt = MasterClient().SetHotel(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllHotelList
                var _rtn = ShareClient().GetHotel(GetHotelSettingObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetHotel(GetHotelSettingObject.GetHotelObjectWithRequiredFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetHotelRt _delReq = GetHotelSettingObject.GetHotelObjectWithRequiredFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetHotel(_delReq , ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetHotelWithCodeExceedingMaxLength() {
            SetHotelRp _rt = null;
            try {
                //Insert
                SetHotelRt _req = GetHotelSettingObject.GetHotelObjectWithCodeExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetHotel(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetHotelWithNameExceedingMaxLength() {
            SetHotelRp _rt = null;
            try {
                //Insert
                SetHotelRt _req = GetHotelSettingObject.GetHotelObjectWithNameExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetHotel(_req, ActionType.INSERT);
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
        public void SetHotelWithMissingRequiredFields() {
            SetHotelRp _rt = null;
            try {

                //Insert
                SetHotelRt _req = GetHotelSettingObject.GetHotelObjectWithMissingRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetHotel(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetHotelWithChineseCode() {
            SetHotelRp _rt = null;
            try {
                //Insert
                SetHotelRt _req = GetHotelSettingObject.GetHotelObjectWithChineseCode(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _rt = MasterClient().SetHotel(_req, ActionType.INSERT);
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
        private bool VerifyInsertedObject(SetHotelRt saveObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetHotel(GetHotelSettingObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wCode == ((saveObj.pLst[0].wCode.Length>20)? saveObj.pLst[0].wCode.Remove(20): saveObj.pLst[0].wCode)
                                    && obj.wSeqNo == saveObj.pLst[0].wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetHotelRt deleteObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetHotel(GetHotelSettingObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wCode == ((deleteObj.pLst[0].wCode.Length > 20) ? deleteObj.pLst[0].wCode.Remove(20) : deleteObj.pLst[0].wCode)
                                    && obj.wSeqNo == deleteObj.pLst[0].wSeqNo
                                    && obj.wStatus == 'T').Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private int GetSequenceNumber() {
            var _rtn = ShareClient().GetHotel(GetHotelSettingObject.GetAllRecordsObject());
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
