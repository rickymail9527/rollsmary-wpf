using System.Runtime.Serialization;
using System.Xml.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    [DataContract]
    [XmlRoot("OptionLst")]
    public class GetDeptRoomOptionsResult {
        [DataMember]
        [XmlArray("AccountTypeLst"), XmlArrayItem("AccountType")]
        public AccountType[] AccountTypeLst { get; set; }

        [DataMember]
        [XmlArray("AgentTypeLst"), XmlArrayItem("AgentType")]
        public AgentType[] AgentTypeLst { get; set; }

        [DataMember]
        [XmlArray("IdentityTypeLst"), XmlArrayItem("IdentityType")]
        public IdentityType[] IdentityTypeLst { get; set; }
    }

    [DataContract]
    public class AccountType {
        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wTitle { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wBackground { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wForeground { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wSeqNo { get; set; }
    }

    [DataContract]
    public class AgentType {
        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wTitle { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wBackground { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wForeground { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wSeqNo { get; set; }
    }

    [DataContract]
    public class IdentityType {
        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wTitle { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wBackground { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wForeground { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wSeqNo { get; set; }
    }
}
