using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Xml.Serialization;

namespace RollsMary.Settlement.Model {
    public class SettlementCurrList {
        [XmlElement]
        public string wTableType { get; set; }
        [XmlElement]
        public string wCurr { get; set; }
        [XmlElement]
        public string wFxRate { get; set; }
        [XmlElement]
        public string wFxRateDivide { get; set; }
        [XmlElement]
        public string wFxRateDaily { get; set; }
        [XmlElement]
        public string wFxRateDivideDaily { get; set; }
        [XmlElement]
        public string wToCurr { get; set; }
    }
}
