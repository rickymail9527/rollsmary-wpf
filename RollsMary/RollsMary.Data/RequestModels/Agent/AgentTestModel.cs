using System;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Agent {
    public class AgentTestModel {
        public long pRefRID { get; set; }
        public string pCategory { get; set; }
        public string pSizeType { get; set; }
        public int? pPageSize { get; set; }
        public int? pPageNum { get; set; }
        public string pConditionXMLStr { get; set; }        

    }
}
