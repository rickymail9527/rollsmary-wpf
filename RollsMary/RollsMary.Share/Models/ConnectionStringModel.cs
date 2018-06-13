using System.Xml.Serialization;

namespace RollsMary.Share.Models {
    public class ConnectionStringModel {
        [XmlElement("IPADDRESS")]
        public string wIPAddress { get; set; }
        [XmlElement("NAME")]
        public string wName { get; set; }
        [XmlElement("CONNECTIONSTRING")]
        public string wConnectionString { get; set; }
    }
}
