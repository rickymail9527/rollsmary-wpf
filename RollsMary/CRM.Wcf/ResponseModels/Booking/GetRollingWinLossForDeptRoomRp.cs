using System;
using System.Runtime.Serialization;
using System.Xml.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetRollingWinLossForDeptRoomRp : BaseRp {
        [DataMember]
        [XmlArray("Group"), XmlArrayItem("Rolling")]
        public GroupRollingWinLoss[] GroupRollingLst { get; set; }

        [DataMember]
        [XmlArray("Company"), XmlArrayItem("Rolling")]
        public CompanyRollingWinLoss[] CompanyRollingLst { get; set; }

        [DataMember]
        public DateTime? wLatestCheckInDT { get; set; }

        [DataMember]
        public decimal? wLatestCheckInAmt { get; set; }
    }

    [DataContract]
    [XmlRoot("Rolling")]
    public class GroupRollingWinLoss {
        [DataMember]
        [XmlAttribute]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wYearMonth { get; set; }

        [DataMember]
        [XmlAttribute]
        public decimal wRollingHKD { get; set; }

        [DataMember]
        [XmlAttribute]
        public decimal wWinLossRatio { get; set; }
    }

    [DataContract]
    [XmlRoot("Rolling")]
    public class CompanyRollingWinLoss {
        [DataMember]
        [XmlAttribute]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wCompNo { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wYearMonth { get; set; }

        [DataMember]
        [XmlAttribute]
        public decimal wRollingHKD { get; set; }

        [DataMember]
        [XmlAttribute]
        public decimal wWinLossRatio { get; set; }
    }

    public class GetRollingWinLossForDeptRoomResult {
        [XmlArray("DataSet"), XmlArrayItem("Record")]
        public GetRollingWinLossForDeptRoomRp[] Result { get; set; }
    }
}