using System.Xml.Serialization;

namespace RollsMary.Share.Models {
    public class WPFClientSiteSetting {
        [XmlElement("ENDPOINT")]
        public string WCFEndPoint { get; set; }
        [XmlElement("COMPNO")]
        public int CompNo { get; set; }
        [XmlElement("CAGECODEIN")]
        public string CageCodeIn { get; set; }
    }
}
