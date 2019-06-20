using System.Collections.Generic;

namespace RollsMary.Share.Models {

    public class PushDataResultModel {
        public List<string> agent_list { get; set; }
        public string code { get; set; }
        public string msg { get; set; }
    }
}