using System.Collections.Generic;

namespace RollsMary.Share.Models {
    public class CheckAgentIVRResultModel {
        public string has_mapped { get; set; }
        public List<CheckAgentIVRResultDtlModel> data { get; set; }
    }
}
