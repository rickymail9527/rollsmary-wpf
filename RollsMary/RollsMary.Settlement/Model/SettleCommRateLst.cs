using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Xml.Serialization;

namespace RollsMary.Settlement.Model {
    public class SettleCommRateLst {
        [XmlElement]
        public string RowID { get; set; }
        [XmlElement]
        public string wLocationGrp { get; set; }
        [XmlElement]
        public string wPlayType { get; set; }
        [XmlElement]
        public string wPlayTypeDesc { get; set; }
        [XmlElement]
        public string wChipCode { get; set; }
        [XmlElement]
        public string wCurrCode { get; set; }
        [XmlElement]
        public string wCommRate { get; set; }
        [XmlElement]
        public string wCommRate_MI { get; set; }

    }
}
