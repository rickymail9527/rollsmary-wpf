using SMSEngine.Models;
using System.Collections.Generic;

namespace RollsMary.DataTests.Models {
    class TestCaseLvlTemplateModel {
        public List<SMSStage1Model> wLvl1Lst { get; set; }
        public List<SMSStage2Model> wLvl2Lst { get; set; }
        public List<SMSStage3Model> wLvl3Lst { get; set; }
    }
}
