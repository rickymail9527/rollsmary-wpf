using System;
using System.Collections.Generic;

namespace RollsMary.UnitTest.Models {

    public class TestInfoModel {
        public string TestProcessID { get; set; }
        public List<TestInfoDtlModel> TestInfoDtl { get; set; }
    }
}