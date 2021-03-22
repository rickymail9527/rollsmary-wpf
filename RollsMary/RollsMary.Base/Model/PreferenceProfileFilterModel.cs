using System.Collections.Generic;

namespace RollsMary.Base.Model {
    public class PreferenceProfileFilterModel {

        public string agentCodeIn { get; set; }
        public string cageCodeIn { get; set; }
        public long customerRID { get; set; }
        public string custType { get; set; }
    }
}
