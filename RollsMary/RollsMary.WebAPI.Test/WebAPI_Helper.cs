
using NUnit.Framework;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.WebAPI.Test
{
    public class WebAPI_Helper
    {
        public static void TestFail(string _rtnMsg, TestCaseModel _t, Stopwatch _sw)
        {
            if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        }

        public static void TestPass(string pPassCount)
        {
            Assert.Pass("Passed: " + pPassCount + "Test(s)");
        }
    }
}
