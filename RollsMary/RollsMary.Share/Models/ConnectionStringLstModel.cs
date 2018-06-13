using System.Collections.Generic;
using System.Xml.Serialization;

namespace RollsMary.Share.Models {
    [XmlRoot("DocumentElement")]
    public class ConnectionStringLstModel {
        public ConnectionStringLstModel() { Items = new List<ConnectionStringModel>(); }
        [XmlElement("Setting")]
        public List<ConnectionStringModel> Items { get; set; }
    }
}
