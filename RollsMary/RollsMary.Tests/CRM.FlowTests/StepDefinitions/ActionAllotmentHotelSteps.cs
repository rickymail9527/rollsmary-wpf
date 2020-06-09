using CRM.Data.DataContext.MasterDataContext;
using CRM.Data.Helpers;
using CRM.Data.Infos.Master;
using CRM.Data.RequestModels.Master;
using NUnit.Framework;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using TechTalk.SpecFlow;
using TechTalk.SpecFlow.Assist;
namespace CRM.DataTests.StepDefinitions {
    [Binding]
    public class ActionAllotmentHotelSteps {
        private MasterInfo __info = null;
        ActionAllotmentHotelSubRt actionResult = null;
        private long __hotelRid;
        private long __roomRid;
        private long? __allotmentHotelRid;
        private bool __isDelete;
        //private long? __allotmentHotelGroupRid;
        private List<GetRoomAllotment_MasterResult> __allotmentHotelGroupList;

        [Given(@"setup db instance")]
        public void GivenSetupDbInstance() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");

            if (__info == null)
                __info = new MasterInfo();

            actionResult = new ActionAllotmentHotelSubRt();
            LoginInfo.wCompMainNo = 10;
        }

        [Given(@"load hotel room data and select hotel and room")]
        public void GivenLoadHotelRoomDataAndSelectHotelAndRoom() {
            GetHotelRoomLstRt _rt = new GetHotelRoomLstRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };
            string _msg = "";
            var _list = __info.GetHotelRoom(_rt, ref _msg);
            if (_list != null && _list.Count() > 0) {
                __hotelRid = _list.Where(x => x.wHotelRid > 0).OrderBy(x => x.wHotelRid).Select(x => x.wHotelRid).FirstOrDefault();
                __roomRid = _list.Where(x => x.wHotelRid == __hotelRid).Select(x => x.RowID).FirstOrDefault();
            }

            Assert.IsTrue(__hotelRid > 0, "no hotel data found");
            Assert.IsTrue(__roomRid > 0, "no room data found");
        }

        [Given(@"these following parameters for AllotmentHotel")]
        public void GivenTheseFollowingParametersForAllotmentHotel(Table table) {
            var model = table.CreateSet<SetAllotmentHotelResult>().FirstOrDefault();
            Assert.IsNotNull(model);

            model.RowID = 0;
            model.wHotelRid = __hotelRid;
            model.wRoomRid = __roomRid;
            model.wCrtDt = DateTime.Now;
            model.wUpdDt = DateTime.Now;

            actionResult.pAllotmentHotelResult = model;

        }

        [Given(@"load AllotmentGroup data and select AllotmentGroup")]
        public void GivenLoadAllotmentGroupDataAndSelectAllotmentGroup() {
            string _msg = "";
            GetRoomAllotmentLstRt _rt = new GetRoomAllotmentLstRt() {
                pStatus = "A",
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };
            var _list = __info.GetRoomAllotment(_rt, ref _msg);
            if (_list != null && _list.Count() > 0) {
                //__allotmentHotelGroupRid = _list.Select(x => x.RowID).FirstOrDefault();
                __allotmentHotelGroupList = _list;
            }

            Assert.IsTrue(__allotmentHotelGroupList != null && __allotmentHotelGroupList.Count > 0, "GetRoomAllotment：no hotelallotmentHotelGroup data found");
        }

        [Given(@"these flollowing parameters for AllotmentHotelDtl")]
        public void GivenTheseFlollowingParametersForAllotmentHotelDtl(Table table) {
            var _list = table.CreateSet<SetAllotmentHotelDtlResult>().ToList();
            Assert.IsNotNull(_list);
            Assert.IsTrue(_list.Count() > 0);
            for (int i = 0; i < _list.Count(); i++) {
                var model = _list[i];
                model.RowID = 0;
                model.wAllotmentGroupRid = __allotmentHotelGroupList[i].RowID;
                model.wCrtDt = DateTime.Now;
                model.wUpdDt = DateTime.Now;

            }

            actionResult.pAllotmentHotelDtlResults = _list.ToList();

        }

        [When(@"I press save AllotmentHotel")]
        public void WhenIPressSaveAllotmentHotel() {
            ActionAllotmentHotelRt _rt = new ActionAllotmentHotelRt();
            _rt.bIp = LoginInfo.wCurrentIp;
            _rt.pResult = actionResult;
            _rt.bActionType = 'I';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            int? _errorCode = 0;
            string _msg = "";
            var _rp = __info.ActionAllotmentHotel(_rt, ActionType.INSERT, ref _errorCode, ref _msg, ref __allotmentHotelRid);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "ActionAllotmentHotel：save AllotmentHotel error: " + _msg);

        }

        [When(@"I press save AllotmentHotelDtl")]
        public void WhenIPressSaveAllotmentHotelDtl() {
            ActionAllotmentHotelRt _rt = new ActionAllotmentHotelRt();
            _rt.bIp = LoginInfo.wCurrentIp;
            _rt.pResult = actionResult;
            _rt.bActionType = 'U';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            int? _errorCode = 0;
            string _msg = "";
            var _rp = __info.ActionAllotmentHotel(_rt, ActionType.UPDATE, ref _errorCode, ref _msg, ref __allotmentHotelRid);
            Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "ActionAllotmentHotel：save AllotmentHotelDtl error: " + _msg);
        }

        [Then(@"the result should return RowID")]
        public void ThenTheResultShouldReturnRowID() {
            Assert.IsTrue(__allotmentHotelRid > 0, "Save AllotmentHotel return id error");

            actionResult.pAllotmentHotelResult.RowID = __allotmentHotelRid ?? 0;
        }

        [Then(@"GetAllotmentHotel should get data")]
        public void ThenGetAllotmentHotelShouldGetData() {
            GetAllotmentHotelLstRt _rt = new GetAllotmentHotelLstRt() {
                pHotelRID = __hotelRid,
                pRoomRID = __roomRid,
                //pAllotmentGroupRid = __allotmentHotelGroupRid,
                pIsSpecialDate = actionResult.pAllotmentHotelResult.wIsSpecialDate,
                pStartDate = actionResult.pAllotmentHotelResult.wStartDate,
                pStatus = actionResult.pAllotmentHotelResult.wStatus,
                bPageSize = 20,
                bPageNum = 1
            };
            string _msg = "";
            var _list = __info.GetAllotmentHotelLst(_rt, ref _msg);
            Assert.IsNotNull(_list);
            var _lst = _list.Where(x => x.wSeqNo == actionResult.pAllotmentHotelResult.wSeqNo);
            Assert.IsTrue(_lst.Count() == 2, String.Format("GetAllotmentHotel: record count({0}) is not correct", _lst.Count()));
        }

        [When(@"I delete AllotmentHotel")]
        public void WhenIDeleteAllotmentHotel() {
            actionResult.pAllotmentHotelDtlResults = new List<SetAllotmentHotelDtlResult>();
            ActionAllotmentHotelRt _rt = new ActionAllotmentHotelRt();
            _rt.bIp = LoginInfo.wCurrentIp;
            _rt.pResult = actionResult;
            _rt.bActionType = 'D';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            int? _errorCode = 0;
            string _msg = "";
            var _rp = __info.ActionAllotmentHotel(_rt, ActionType.DELETE, ref _errorCode, ref _msg, ref __allotmentHotelRid);
            // 使用過的房額是不可以Delete的，以下判斷方法有問題
            if (_errorCode == 3001) {
                __isDelete = false;
            } else {
                __isDelete = true;
                Assert.IsTrue(AcsUtils.IsOutputMessageOK(_msg, _errorCode), "ActionAllotmentHotel：delete AllotmentHotel error: " + _msg);
            }
        }

        [Then(@"GetAllotmentHotel should query nothing")]
        public void ThenGetAllotmentHotelShouldQueryNothing() {
            GetAllotmentHotelLstRt _rt = new GetAllotmentHotelLstRt() {
                pHotelRID = __hotelRid,
                pRoomRID = __roomRid,
                //pAllotmentGroupRid = __allotmentHotelGroupRid,
                pIsSpecialDate = actionResult.pAllotmentHotelResult.wIsSpecialDate,
                pStartDate = actionResult.pAllotmentHotelResult.wStartDate,
                pStatus = actionResult.pAllotmentHotelResult.wStatus,
                bPageSize = 20,
                bPageNum = 1
            };
            string _msg = "";
            var _list = __info.GetAllotmentHotelLst(_rt, ref _msg);
            Assert.IsNotNull(_list);
            var _count = _list.Count(x => x.wSeqNo == actionResult.pAllotmentHotelResult.wSeqNo);
            Assert.IsTrue(__isDelete ? _count == 0 : _count == 2, String.Format("GetAllotmentHotel: record count{0} is not correct", _count));
        }
    }
}
