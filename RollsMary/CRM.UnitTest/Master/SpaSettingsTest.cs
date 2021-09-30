using CRM.UnitTest.Master.Hotel;
using CRM.UnitTest.Master.Spa;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class SpaSettingsTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllSpaList() {
            try {

                var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveSpaList() {
            try {

                var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.WLst.All(x => x.wStatus == 'A')));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedSpaList() {
            try {

                var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount >= 0 || (_rtn.wRecordCount > 0 && _rtn.WLst.All(x => x.wStatus == 'T')));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetSpaDetailWithAllFields() {
            SetSpaDetailRp _rt = null;
            try {
                SetSpaDetailRt _req = GetSpaSettingsObject.GetSpaDetailObjectWithAllFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _req.pLst[0].wHotelRid = GetAllHotelList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().SetSpaDetail(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllSpaList
                var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetSpaDetail(GetSpaSettingsObject.GetSpaDetailObjectWithAllFields(ActionType.UPDATE, _rtn.WLst[_rtn.WLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetSpaDetailRt _delReq = GetSpaSettingsObject.GetSpaDetailObjectWithAllFields(ActionType.DELETE, _rtn.WLst[_rtn.WLst.Length - 1]);
                _rt = MasterClient().SetSpaDetail(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetSpaDetailWithRequiredFields() {
            SetSpaDetailRp _rt = null;
            try {
                SetSpaDetailRt _req = GetSpaSettingsObject.GetSpaDetailObjectWithRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                
                //Insert
                _rt = MasterClient().SetSpaDetail(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllSpaList
                var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetSpaDetail(GetSpaSettingsObject.GetSpaDetailObjectWithRequiredFields(ActionType.UPDATE, _rtn.WLst[_rtn.WLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetSpaDetailRt _delReq = GetSpaSettingsObject.GetSpaDetailObjectWithRequiredFields(ActionType.DELETE, _rtn.WLst[_rtn.WLst.Length - 1]);
                _rt = MasterClient().SetSpaDetail(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetSpaDetailWithNameExceedingMaxLength() {
            SetSpaDetailRp _rt = null;
            try {
                SetSpaDetailRt _req = GetSpaSettingsObject.GetSpaDetailObjectWithNameExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _req.pLst[0].wHotelRid = GetAllHotelList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().SetSpaDetail(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllSpaList
                var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetSpaDetail(GetSpaSettingsObject.GetSpaDetailObjectWithNameExceedingMaxLength(ActionType.UPDATE, _rtn.WLst[_rtn.WLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetSpaDetailRt _delReq = GetSpaSettingsObject.GetSpaDetailObjectWithNameExceedingMaxLength(ActionType.DELETE, _rtn.WLst[_rtn.WLst.Length - 1]);
                _rt = MasterClient().SetSpaDetail(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetSpaDetailWithAddressExceedingMaxLength() {
            SetSpaDetailRp _rt = null;
            try {
                SetSpaDetailRt _req = GetSpaSettingsObject.GetSpaDetailObjectWithAddressExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _req.pLst[0].wHotelRid = GetAllHotelList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().SetSpaDetail(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllSpaList
                var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetSpaDetail(GetSpaSettingsObject.GetSpaDetailObjectWithAddressExceedingMaxLength(ActionType.UPDATE, _rtn.WLst[_rtn.WLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetSpaDetailRt _delReq = GetSpaSettingsObject.GetSpaDetailObjectWithAddressExceedingMaxLength(ActionType.DELETE, _rtn.WLst[_rtn.WLst.Length - 1]);
                _rt = MasterClient().SetSpaDetail(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetSpaDetailWithWorkHoursExceedingMaxLength() {
            SetSpaDetailRp _rt = null;
            try {
                SetSpaDetailRt _req = GetSpaSettingsObject.GetSpaDetailObjectWithWorkHoursExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _req.pLst[0].wHotelRid = GetAllHotelList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().SetSpaDetail(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllSpaList
                var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetSpaDetail(GetSpaSettingsObject.GetSpaDetailObjectWithWorkHoursExceedingMaxLength(ActionType.UPDATE, _rtn.WLst[_rtn.WLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetSpaDetailRt _delReq = GetSpaSettingsObject.GetSpaDetailObjectWithWorkHoursExceedingMaxLength(ActionType.DELETE, _rtn.WLst[_rtn.WLst.Length - 1]);
                _rt = MasterClient().SetSpaDetail(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetSpaDetailWithRemarkExceedingMaxLength() {
            SetSpaDetailRp _rt = null;
            try {
                SetSpaDetailRt _req = GetSpaSettingsObject.GetSpaDetailObjectWithRemarkExceedingMaxLength(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _req.pLst[0].wHotelRid = GetAllHotelList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().SetSpaDetail(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllSpaList
                var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetSpaDetail(GetSpaSettingsObject.GetSpaDetailObjectWithRemarkExceedingMaxLength(ActionType.UPDATE, _rtn.WLst[_rtn.WLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetSpaDetailRt _delReq = GetSpaSettingsObject.GetSpaDetailObjectWithRemarkExceedingMaxLength(ActionType.DELETE, _rtn.WLst[_rtn.WLst.Length - 1]);
                _rt = MasterClient().SetSpaDetail(_delReq, ActionType.DELETE);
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
        public void SetSpaDetailWithMissingRequiredField() {
            SetSpaDetailRp _rt = null;
            try {
                SetSpaDetailRt _req = GetSpaSettingsObject.GetSpaDetailObjectWithMissingRequiredField(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _req.pLst[0].wHotelRid = GetAllHotelList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().SetSpaDetail(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg, "Some of the required field is missing.");
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Helper Methods
        private bool VerifyInsertedObject(SetSpaDetailRt saveObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.WLst.Where(
                                        obj => obj.wName == ((saveObj.pLst[0].wName.Length > 100) ? saveObj.pLst[0].wName.Remove(100) : saveObj.pLst[0].wName)
                                    && obj.wSeqNo == saveObj.pLst[0].wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetSpaDetailRt deleteObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.WLst.Where(
                                        obj => obj.wName == ((deleteObj.pLst[0].wName.Length > 100) ? deleteObj.pLst[0].wName.Remove(20) : deleteObj.pLst[0].wName)
                                    && obj.wSeqNo == deleteObj.pLst[0].wSeqNo
                                    && obj.wStatus == 'T').Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private int GetSequenceNumber() {
            var _rtn = MasterClient().GetSpaDetail(GetSpaSettingsObject.GetAllRecordsObject());
            int seqNo = 0;
            Assert.AreEqual<string>("OK", _rtn.msg);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                seqNo = _rtn.WLst.Max(obj => obj.wSeqNo) + 1;
            } else {
                seqNo = 1;
            }
            return seqNo;
        }

        public ShareService.GetHotelResult[] GetAllHotelList() {
            ShareService.GetHotelResult[] _lst = null;
            ShareService.GetHotelRp _u = ShareClient().GetHotel(GetHotelSettingObject.GetAllRecordsObject());
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    _lst = _u.wLst;
                }
            }
            return _lst;
        }
        #endregion
    }
}
