using System;
using System.Collections.Generic;

namespace MissingUnitTestCases.Model {
    public class CompareModel {
        public string Project { get; set; }
        public string ClassName { get; set; }
        public List<CompareDtlModel> SourceClass { get; set; }
        public List<CompareDtlModel> TestingClass { get; set; }
    }
}
