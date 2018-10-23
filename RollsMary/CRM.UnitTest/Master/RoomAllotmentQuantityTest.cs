using CRM.UnitTest.Master.Hotel;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class RoomAllotmentQuantityTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllRoomAllotmentQuantityList() {
            try {

                var _rtn = MasterClient().GetAllotmentHotel(GetRoomAllotmentQuantityObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveRoomAllotmentQuantityList() {
            try {

                var _rtn = MasterClient().GetAllotmentHotel(GetRoomAllotmentQuantityObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A'));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedRoomAllotmentQuantityList() {
            try {

                var _rtn = MasterClient().GetAllotmentHotel(GetRoomAllotmentQuantityObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T'));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetRoomAllotmentQuantityWithAllFields() {
            ActionAllotHotelRp _rt = null;
            try {
                Assert.IsTrue(LoadHotelRoomList().Count() > 0,"Hotel-Room not present");
                ActionAllotmentHotelRt _req = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithAllFields(ActionType.INSERT);
                _req.pResult.pAllotmentHotelResult.wSeqNo = GetSequenceNumber();
                _req.pResult.pAllotmentHotelResult.wHotelRid = LoadHotelRoomList().FirstOrDefault().wHotelRid;
                _req.pResult.pAllotmentHotelResult.wRoomRid = LoadHotelRoomList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().ActionAllotmentHotel(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllRoomAllotmentList
                var _rtn = MasterClient().GetAllotmentHotel(GetRoomAllotmentQuantityObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().ActionAllotmentHotel(GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionAllotmentHotelRt _delReq = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionAllotmentHotel(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetRoomAllotmentQuantityWithNoSpecialPeriod() {
            ActionAllotHotelRp _rt = null;
            try {
                Assert.IsTrue(LoadHotelRoomList().Count() > 0, "Hotel-Room not present");
                ActionAllotmentHotelRt _req = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithNoSpecialPeriod(ActionType.INSERT);
                _req.pResult.pAllotmentHotelResult.wSeqNo = GetSequenceNumber();
                _req.pResult.pAllotmentHotelResult.wHotelRid = LoadHotelRoomList().FirstOrDefault().wHotelRid;
                _req.pResult.pAllotmentHotelResult.wRoomRid = LoadHotelRoomList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().ActionAllotmentHotel(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllRoomAllotmentList
                var _rtn = MasterClient().GetAllotmentHotel(GetRoomAllotmentQuantityObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().ActionAllotmentHotel(GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithNoSpecialPeriod(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionAllotmentHotelRt _delReq = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithNoSpecialPeriod(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionAllotmentHotel(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetRoomAllotmentQuantityWithRequiredFields() {
            ActionAllotHotelRp _rt = null;
            try {
                Assert.IsTrue(LoadHotelRoomList().Count() > 0, "Hotel-Room not present");
                ActionAllotmentHotelRt _req = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithRequiredFields(ActionType.INSERT);
                _req.pResult.pAllotmentHotelResult.wSeqNo = GetSequenceNumber();
                _req.pResult.pAllotmentHotelResult.wHotelRid = LoadHotelRoomList().FirstOrDefault().wHotelRid;
                _req.pResult.pAllotmentHotelResult.wRoomRid = LoadHotelRoomList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().ActionAllotmentHotel(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllRoomAllotmentList
                var _rtn = MasterClient().GetAllotmentHotel(GetRoomAllotmentQuantityObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().ActionAllotmentHotel(GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithRequiredFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionAllotmentHotelRt _delReq = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithRequiredFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionAllotmentHotel(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetRoomAllotmentQuantityWithSameStartEndDate() {
            ActionAllotHotelRp _rt = null;
            try {
                Assert.IsTrue(LoadHotelRoomList().Count() > 0, "Hotel-Room not present");
                ActionAllotmentHotelRt _req = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithSameStartEndDate(ActionType.INSERT);
                _req.pResult.pAllotmentHotelResult.wSeqNo = GetSequenceNumber();
                _req.pResult.pAllotmentHotelResult.wHotelRid = LoadHotelRoomList().FirstOrDefault().wHotelRid;
                _req.pResult.pAllotmentHotelResult.wRoomRid = LoadHotelRoomList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().ActionAllotmentHotel(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllRoomAllotmentList
                var _rtn = MasterClient().GetAllotmentHotel(GetRoomAllotmentQuantityObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().ActionAllotmentHotel(GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithSameStartEndDate(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionAllotmentHotelRt _delReq = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithSameStartEndDate(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionAllotmentHotel(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetRoomAllotmentQuantityWithAllotments() {
            ActionAllotHotelRp _rt = null;
            try {
                Assert.IsTrue(LoadHotelRoomList().Count() > 0, "Hotel-Room not present");
                ActionAllotmentHotelRt _req = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithAllFields(ActionType.INSERT);
                _req.pResult.pAllotmentHotelResult.wSeqNo = GetSequenceNumber();
                _req.pResult.pAllotmentHotelResult.wHotelRid = LoadHotelRoomList().FirstOrDefault().wHotelRid;
                _req.pResult.pAllotmentHotelResult.wRoomRid = LoadHotelRoomList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().ActionAllotmentHotel(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllRoomAllotmentList
                var _rtn = MasterClient().GetAllotmentHotel(GetRoomAllotmentQuantityObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                var eAllotmentHotelRid = _rtn.wLst[_rtn.wLst.Length - 1].RowID;
                Assert.IsTrue(LoadRoomAllotment().Count()>0,"Room Allotment not present");


                ActionAllotmentHotelRt _updReq = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]);
                ShareService.GetRoomAllotmentResult[] roomAllt = LoadRoomAllotment();
                SetAllotmentHotelDtlResult[] _allHr = new SetAllotmentHotelDtlResult[1];
                if (roomAllt.Count() > 0) {
                    _allHr[0] = new SetAllotmentHotelDtlResult();
                    _allHr[0].RowID = 0;
                    _allHr[0].wAllotmentGroupRid = roomAllt.FirstOrDefault().RowID;
                    _allHr[0].wSunQty = 5;
                    _allHr[0].wMonQty = 5;
                    _allHr[0].wTueQty = 5;
                    _allHr[0].wWedQty = 5;
                    _allHr[0].wThuQty = 5;
                    _allHr[0].wFriQty = 5;
                    _allHr[0].wSatQty = 5;
                    _allHr[0].wCrtBy = 1;
                    _allHr[0].wCrtDt = DateTime.Now;
                    _allHr[0].wUpdBy = 1;
                    _allHr[0].wUpdDt = DateTime.Now;
                }
                _updReq.pResult.pAllotmentHotelDtlResults = _allHr;
                //Update
                _rt = MasterClient().ActionAllotmentHotel(_updReq, ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Delete
                ActionAllotmentHotelRt _delReq = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().ActionAllotmentHotel(_delReq, ActionType.DELETE);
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
        public void SetRoomAllotmentQuantityWithMissingRequiredFields() {
            ActionAllotHotelRp _rt = null;
            try {
                Assert.IsTrue(LoadHotelRoomList().Count() > 0, "Hotel-Room not present");
                ActionAllotmentHotelRt _req = GetRoomAllotmentQuantityObject.GetRoomAllotmentQuantityObjectWithMissingRequiredFields(ActionType.INSERT);
               
                //Insert
                _rt = MasterClient().ActionAllotmentHotel(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg, "Some of the required field is missing");
                Assert.IsTrue(_rt.wLst.Count() > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Helper Methods
        private int GetSequenceNumber() {
            var _rtn = MasterClient().GetAllotmentHotel(GetRoomAllotmentQuantityObject.GetAllRecordsObject());
            int seqNo = 0;
            Assert.AreEqual<string>("OK", _rtn.msg);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                seqNo = _rtn.wLst.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
            } else {
                seqNo = 1;
            }
            return seqNo;
        }

        private bool VerifyInsertedObject(ActionAllotmentHotelRt saveObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetAllotmentHotel(GetRoomAllotmentQuantityObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                       obj => obj.wRoomRid == (saveObj.pResult.pAllotmentHotelResult.wRoomRid)
                                    && obj.wHotelRid == saveObj.pResult.pAllotmentHotelResult.wHotelRid
                                    && obj.wSeqNo == saveObj.pResult.pAllotmentHotelResult.wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(ActionAllotmentHotelRt deleteObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetAllotmentHotel(GetRoomAllotmentQuantityObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        
                                       obj => obj.wRoomRid == (deleteObj.pResult.pAllotmentHotelResult.wRoomRid)
                                    && obj.wHotelRid == deleteObj.pResult.pAllotmentHotelResult.wHotelRid 
                                    && obj.wSeqNo == deleteObj.pResult.pAllotmentHotelResult.wSeqNo
                                    && obj.wStatus == 'T').Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private ShareService.GetHotelRoomResult[] LoadHotelRoomList() {
            ShareService.GetHotelRoomResult[] _lst = null;
            ShareService.GetHotelRoomRp _u = ShareClient().GetHotelRoom(GetHotelRoomNameSettingObject.GetAllRecordsObject());

            if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                _lst = _u.wLst;
            }
            return _lst;
        }

        private ShareService.GetRoomAllotmentResult[] LoadRoomAllotment() {
            ShareService.GetRoomAllotmentResult[] _lst = null;
            ShareService.GetRoomAllotmentRp _u = ShareClient().GetRoomAllotment(GetRoomAllotmentNameObject.GetAllRecordsObject());

            if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                _lst = _u.wLst;
            }
            return _lst;
        }
        
        #endregion
    }
}
