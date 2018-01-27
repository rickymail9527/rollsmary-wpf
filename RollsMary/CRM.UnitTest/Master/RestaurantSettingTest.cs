using CRM.UnitTest.Master.Restaurant;
using CRM.UnitTest.MasterService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using System;
using System.Linq;

namespace CRM.UnitTest.Master {
    [TestClass]
    public partial class RestaurantSettingTest : ServiceBase {
        #region Positive Scenarios

        #endregion

        #region Negative Scenarios

        #endregion

        #region Helper Methods
        private bool VerifyInsertedObject(SetRestaurantSettingResult saveObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetRestaurantSettings(GetRestaurantSettingObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wName == ((saveObj.wName.Length > 100) ? saveObj.wName.Remove(100) : saveObj.wName)
                                    && obj.wSeqNo == saveObj.wSeqNo).Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private bool VerifyDeletedObject(SetRestaurantSettingResult deleteObj) {
            bool isSuccess = false;
            var _rtn = ShareClient().GetRestaurantSettings(GetRestaurantSettingObject.GetAllRecordsObject());
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                int compareObjCount = _rtn.wLst.Where(
                                        obj => obj.wName == ((deleteObj.wName.Length > 100) ? deleteObj.wName.Remove(20) : deleteObj.wName)
                                    && obj.wSeqNo == deleteObj.wSeqNo
                                    && obj.wStatus == "CL").Count();
                isSuccess = (compareObjCount > 0) ? true : false;
            }
            return isSuccess;
        }

        private int GetSequenceNumber() {
            var _rtn = ShareClient().GetRestaurantSettings(GetRestaurantSettingObject.GetAllRecordsObject());
            int seqNo = 0;
            Assert.AreEqual<string>("OK", _rtn.msg);
            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                seqNo = _rtn.wLst.Max(obj => obj.wSeqNo) + 1;
            } else {
                seqNo = 1;
            }
            return seqNo;
        }

        public ShareService.GetHotelResult[] GetAllHotelList() {
            ShareService.GetHotelResult[] _lst = null;
            ShareService.GetHotelRp _u = ShareClient().GetHotel(Hotel.GetHotelSettingObject.GetAllRecordsObject());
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
