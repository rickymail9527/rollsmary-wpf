using CRM.UnitTest.Master.Hotel;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class RoomSellingPriceAndCostTest : ServiceBase {
        #region Positive Scenarios
        #region Filters
        [TestMethod]
        public void GetAllRoomSellingPriceAndCostList() {
            try {

                var _rtn = MasterClient().GetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetActiveRoomSellingPriceAndCostList() {
            try {

                var _rtn = MasterClient().GetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetActiveRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'A'));
            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void GetTerminatedRoomSellingPriceAndCostList() {
            try {

                var _rtn = MasterClient().GetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetTerminatedRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0 && _rtn.wLst.All(x => x.wStatus == 'T'));
            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Insert Update Delete
        [TestMethod]
        public void SetRoomSellingPriceAndCostWithAllFields() {
            SetHotelRoomPricingRp _rt = null;
            try {
                Assert.IsTrue(LoadHotelRoomList().Count() > 0, "Hotel-Room not present");
                SetHotelRoomPricingRt _req = GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostObjectWithAllFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _req.pLst[0].wHotelRoomRid = LoadHotelRoomList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().SetHotelRoomPricing(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllRoomSellingPriceList
                var _rtn = MasterClient().GetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostObjectWithAllFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetHotelRoomPricingRt _delReq = GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostObjectWithAllFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetHotelRoomPricing(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetRoomSellingPriceAndCostWithRequiredFields() {
            SetHotelRoomPricingRp _rt = null;
            try {
                Assert.IsTrue(LoadHotelRoomList().Count() > 0, "Hotel-Room not present");
                SetHotelRoomPricingRt _req = GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostObjectWithRequiredFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _req.pLst[0].wHotelRoomRid = LoadHotelRoomList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().SetHotelRoomPricing(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllRoomSellingPriceList
                var _rtn = MasterClient().GetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostObjectWithRequiredFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetHotelRoomPricingRt _delReq = GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostObjectWithRequiredFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetHotelRoomPricing(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }

        [TestMethod]
        public void SetRoomSellingPriceAndCostWithNoSpecialPeriod() {
            SetHotelRoomPricingRp _rt = null;
            try {
                Assert.IsTrue(LoadHotelRoomList().Count() > 0, "Hotel-Room not present");
                SetHotelRoomPricingRt _req = GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostObjectWithNoSpecialPeriod(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _req.pLst[0].wHotelRoomRid = LoadHotelRoomList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().SetHotelRoomPricing(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllRoomSellingPriceList
                var _rtn = MasterClient().GetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostObjectWithNoSpecialPeriod(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetHotelRoomPricingRt _delReq = GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostObjectWithNoSpecialPeriod(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetHotelRoomPricing(_delReq, ActionType.DELETE);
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
        public void SetRoomSellingPriceAndCostWithSPMissingEndDateFields() {
            SetHotelRoomPricingRp _rt = null;
            try {
                Assert.IsTrue(LoadHotelRoomList().Count() > 0, "Hotel-Room not present");
                SetHotelRoomPricingRt _req = GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostWithSPMissingEndDateFields(ActionType.INSERT);
                _req.pLst[0].wSeqNo = GetSequenceNumber();
                _req.pLst[0].wHotelRoomRid = LoadHotelRoomList().FirstOrDefault().RowID;
                //Insert
                _rt = MasterClient().SetHotelRoomPricing(_req, ActionType.INSERT);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Compare Object
                Assert.IsTrue(VerifyInsertedObject(_req));

                //GetAllHotelList
                var _rtn = MasterClient().GetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                Assert.IsTrue(_rtn.wRecordCount > 0);

                //Update
                _rt = MasterClient().SetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostWithSPMissingEndDateFields(ActionType.UPDATE, _rtn.wLst[_rtn.wLst.Length - 1]), ActionType.UPDATE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(_rt.wRecordCount > 0);

                //Delete
                SetHotelRoomPricingRt _delReq = GetRoomSellingPriceAndCostObject.GetRoomSellingPriceAndCostWithSPMissingEndDateFields(ActionType.DELETE, _rtn.wLst[_rtn.wLst.Length - 1]);
                _rt = MasterClient().SetHotelRoomPricing(_delReq, ActionType.DELETE);
                Assert.AreEqual<string>("OK", _rt.msg);
                Assert.IsTrue(VerifyDeletedObject(_delReq));

            } catch (Exception) {
                throw;
            }
        }
        #endregion

        #region Helper Methods
        private int GetSequenceNumber() {
            var _rtn = MasterClient().GetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetAllRecordsObject());
            int seqNo = 0;
            Assert.AreEqual<string>("OK", _rtn.msg);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                seqNo = _rtn.wLst.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
            } else {
                seqNo = 1;
            }
            return seqNo;
        }

        private bool VerifyInsertedObject(SetHotelRoomPricingRt saveObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                       obj => obj.wHotelRoomRid == (saveObj.pLst.FirstOrDefault().wHotelRoomRid)
                                    && obj.wSeqNo == saveObj.pLst.FirstOrDefault().wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetHotelRoomPricingRt deleteObj) {
            bool isSuccess = false;
            var _rtn = MasterClient().GetHotelRoomPricing(GetRoomSellingPriceAndCostObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(

                                       obj => obj.wHotelRoomRid == (deleteObj.pLst.FirstOrDefault().wHotelRoomRid)
                                    && obj.wSeqNo == deleteObj.pLst.FirstOrDefault().wSeqNo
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
        #endregion
    }
}
