using System;
using System.Collections.Generic;
using NUnit.Framework;
using RollsMary.UnitTest.Models;
using RollsMary.Share.Helper;
using RollsMary.WebAPI.CRMDB.Controllers.V1;
using System.Linq;
using System.Diagnostics;
using Newtonsoft.Json;
using System.Reflection;
using RollsMary.WebAPI.RoliPad.Controllers.V1;
using System.Web.Http.Results;
using RollsMary.WebAPI.RoliPad.Models.ResponseModels;
using RollsMary.WebAPI.RoliPad.Models.RequestModels;

namespace RollsMary.WebAPI.Test {
    [TestFixture()]
    public class WebAPI_RoliPad_Test {
        /*
                private List<TestCaseModel> __testCaseList = null;
                private ApiIPADController __info = null;

                [OneTimeSetUp]
                public void Setup() {
                    try {
                        UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                        if (__testCaseList == null) {
                            __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_RoliPadAPI");
                        }

                        if (__info == null)
                            __info = new ApiIPADController();
                    } catch (System.Exception) {

                        throw;
                    }
                }



                [Test()]
                public void GetCompListTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompList").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        JsonResult<GetCompListRp> _rtnList = __info.GetCompList();
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void RoliPadLoginTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "RoliPadLogin").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        JsonResult<GetStaffRp> _rtnList = __info.RoliPadLogin(JsonConvert.DeserializeObject<GetLoginRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void RoliPadLogoutTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "RoliPadLogout").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        WsMsg _rtnList = __info.RoliPadLogout(JsonConvert.DeserializeObject<GetLoginRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void GetLookupRtTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLookups").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        JsonResult<GetLookupListRp> _rtnList = __info.GetLookups(JsonConvert.DeserializeObject<GetLookupRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void GetLookupLangsTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLookupLangs").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        JsonResult<GetLookupListRp> _rtnList = __info.GetLookupLangs(JsonConvert.DeserializeObject<GetLookupRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void GetCountryListTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCountryList").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        JsonResult<GetCountryListRp> _rtnList = __info.GetCountryList();
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void GetCountryItemListTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCountryItemList").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        JsonResult<GetCountryListRp> _rtnList = __info.GetCountryItemList(JsonConvert.DeserializeObject<GetCountryItemListRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void GetAddressItemListTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAddressItemList").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        JsonResult<GetCountryListRp> _rtnList = __info.GetAddressItemList(JsonConvert.DeserializeObject<GetCountryItemListRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void CheckActionCodeTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckActionCode").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        JsonResult<GetStaffRp> _rtnList = __info.CheckActionCode(JsonConvert.DeserializeObject<CheckAuthCodeRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void CheckAuthCodeTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckAuthCodeRt").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        JsonResult<GetStaffRp> _rtnList = __info.CheckAuthCode(JsonConvert.DeserializeObject<CheckAuthCodeRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void CheckAgentNoExistTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckAgentNoExist").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        WsMsg _rtnList = __info.CheckAgentNoExist(JsonConvert.DeserializeObject<CheckAgentExistCodeRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void CheckAgentCodeOldExistTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckAgentCodeOldExist").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        WsMsg _rtnList = __info.CheckAgentNoExist(JsonConvert.DeserializeObject<CheckAgentExistCodeRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void CheckGroupNoFormatTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckGroupNoFormat").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        WsMsg _rtnList = __info.CheckGroupNoFormat(JsonConvert.DeserializeObject<CheckGroupNoFormatRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void SearchAgentByCodeTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SearchAgentByCode").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        JsonResult<AgentRp> _rtnList = __info.SearchAgentByCode(JsonConvert.DeserializeObject<GetAgentByCodeRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }

                [Test()]
                public void SearchAgentDtlByCodeTest() {
                    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SearchAgentDtlByCode").ToList();
                    foreach (TestCaseModel _t in _tcl) {
                        string _rtnMsg = "";
                        Stopwatch _sw = Stopwatch.StartNew();
                        JsonResult<AgentDtlRp> _rtnList = __info.SearchAgentDtlByCode(JsonConvert.DeserializeObject<GetAgentByCodeRt>(_t.wInputJson));
                        WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
                    }
                    WebAPI_Helper.TestPass(_tcl.Count.ToString());
                }
        */

    }
}
