using System.Collections.Generic;
using System.Xml.Serialization;

namespace RollsMary.Share.Models {
    [XmlRoot("DocumentElement")]
    public class SiteSettingLst {
        public SiteSettingLst() { Items = new List<WPFClientSiteSetting>(); }
        [XmlElement("Setting")]
        public List<WPFClientSiteSetting> Items { get; set; }
    }
}
