using System;
using System.Xml.Serialization;

namespace RollsMary.Share.Models {
    public class DualMonDataModel {
        [XmlElement("wImgURL")]
        public string wImgURL { get; set; }

        [XmlElement("wMsgType")]
        public string wMsgType { get; set; }

        [XmlElement("wMsgInfo")]
        public string wMsgInfo { get; set; }

        [XmlElement("wRollsMaryForMoniterKey")]
        public string wRollsMaryForMoniterKey { get; set; }

        [XmlElement("wAgentCode")]
        public string wAgentCode { get; set; }

        [XmlElement("wAgentCName")]
        public string wAgentCName { get; set; }

        [XmlElement("wType")]
        public string wType { get; set; }

        [XmlElement("wTranType")]
        public string wTranType { get; set; }

        [XmlElement("wCurDateTime")]
        public DateTime wCurDateTime { get; set; }

        [XmlElement("wAmount")]
        public decimal? wAmount { get; set; }

        [XmlElement("wChipCode")]
        public string wChipCode { get; set; }

        [XmlElement("wCurrCode")]
        public string wCurrCode { get; set; }

        [XmlElement("wTotalAmount")]
        public decimal? wTotalAmount { get; set; }
    }
}
