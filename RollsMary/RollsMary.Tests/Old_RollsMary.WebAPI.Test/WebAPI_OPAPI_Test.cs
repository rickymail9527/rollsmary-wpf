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
using RollsMary.WebAPI.OpAPI.Controllers.V1;
using RollsMary.WebAPI.OpAPI.Models;
using RollsMary.Data.RequestModels.WebApi;

namespace RollsMary.WebAPI.Test {
    [TestFixture()]
    public class WebAPI_OPAPI_Test {
        /*
        private List<TestCaseModel> __testCaseList = null;
        private ApiOpAPIController __info = null;

        [OneTimeSetUp]
        public void Setup()
        {
            try
            {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null)
                {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_OP");
                }

                if (__info == null)
                    __info = new ApiOpAPIController();
            }
            catch (System.Exception)
            {

                throw;
            }
        }

  

        [Test()]
        public void GetOpsCustBlackListInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOpsCustBlackListInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                OPAPI_GetOpsCustBlackListInfo _rtnList = __info.GetOpsCustBlackListInfo(JsonConvert.DeserializeObject<OPAPI_GetOpsCustBlackListInfoRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetInvoiceInfoTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetInvoiceInfo").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                OPAPI_GetInvoiceInfo _rtnList = __info.GetInvoiceInfo(JsonConvert.DeserializeObject<OPAPI_GetInvoiceInfoRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }

        [Test()]
        public void GetListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetList").ToList();
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetList(JsonConvert.DeserializeObject<ListRt>(_t.wInputJson));
                WebAPI_Helper.TestFail(_rtnMsg, _t, _sw);
            }
            WebAPI_Helper.TestPass(_tcl.Count.ToString());
        }
        */

    }
}
