using System;
using System.Runtime.Serialization;
using System.Xml.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    [DataContract]
    [XmlRoot("OptionLst")]
    public class GetDeptRoomOptionsResult {
        [DataMember]
        [XmlArray("RequestDeptLst"), XmlArrayItem("RequestDept")]
        public RequestDept[] wRequestDeptLst { get; set; }

        [DataMember]
        [XmlArray("RegionLst"), XmlArrayItem("Region")]
        public Region[] wRegionLst { get; set; }

        [DataMember]
        [XmlArray("EventTypeLst"), XmlArrayItem("EventType")]
        public EventType[] wEventTypeLst { get; set; }

        [DataMember]
        [XmlArray("DeptStatusLst"), XmlArrayItem("DeptStatus")]
        public DeptStatus[] wDeptStatusLst { get; set; }

        [DataMember]
        [XmlArray("RequestStatusLst"), XmlArrayItem("RequestStatus")]
        public RequestStatus[] wRequestStatusLst { get; set; }

        [DataMember]
        [XmlArray("HotelLst"), XmlArrayItem("Hotel")]
        public Hotel[] wHotelLst { get; set; }

        [DataMember]
        [XmlArray("HotelRoomLst"), XmlArrayItem("HotelRoom")]
        public HotelRoom[] wHotelRoomLst { get; set; }

        [DataMember]
        [XmlArray("EventLst"), XmlArrayItem("Event")]
        public Event[] wEventLst { get; set; }

        [DataMember]
        [XmlArray("AccountTypeLst"), XmlArrayItem("AccountType")]
        public AccountType[] wAccountTypeLst { get; set; }

        [DataMember]
        [XmlArray("AgentTypeLst"), XmlArrayItem("AgentType")]
        public AgentType[] wAgentTypeLst { get; set; }

        [DataMember]
        [XmlArray("IdentityTypeLst"), XmlArrayItem("IdentityType")]
        public IdentityType[] wIdentityTypeLst { get; set; }

        [DataMember]
        [XmlArray("AgentLevelLst"), XmlArrayItem("AgentLevel")]
        public AgentLevel[] wAgentLevelLst { get; set; }

        [DataMember]
        [XmlArray("StaffLst"), XmlArrayItem("Staff")]
        public Staff[] wStaffLst { get; set; }
    }

    [DataContract]
    public class RequestDept {
        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wTitle { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wSeqNo { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wStatus { get; set; }
    }

    [DataContract]
    public class Region {
        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wTitle { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wStatus { get; set; }
    }

    [DataContract]
    public class EventType {
        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wTitle { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wSeqNo { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wStatus { get; set; }
    }

    [DataContract]
    public class DeptStatus {
        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wTitle { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wColor { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wSeqNo { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wStatus { get; set; }
    }

    [DataContract]
    public class RequestStatus {
        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wTitle { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wColor { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wSeqNo { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wStatus { get; set; }
    }

    [DataContract]
    public class Hotel {
        [DataMember]
        [XmlAttribute]
        public long RowID { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wName { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wRegion { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wIsBase { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wStatus { get; set; }
    }

    [DataContract]
    public class HotelRoom {
        [DataMember]
        [XmlAttribute]
        public long RowID { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wName { get; set; }

        [DataMember]
        [XmlAttribute]
        public long wHotelRID { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wStatus { get; set; }
    }

    [DataContract]
    public class Event {
        [DataMember]
        [XmlAttribute]
        public long RowID { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wName { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public DateTime wStartDate { get; set; }

        [DataMember]
        [XmlAttribute]
        public DateTime wEndDate { get; set; }

        [DataMember]
        [XmlAttribute]
        public DateTime wBookingStartDate { get; set; }

        [DataMember]
        [XmlAttribute]
        public DateTime wBookingEndDate { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wColorRGB { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wStatus { get; set; }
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

    [DataContract]
    public class AgentLevel {
        [DataMember]
        [XmlAttribute]
        public string wCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wTitle { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wBackground { get; set; }
    }

    [DataContract]
    public class Staff {
        [DataMember]
        [XmlAttribute]
        public long RowID { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wCName { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wEName { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wDept { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wDeskTel { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wPrivateTel { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wStatus { get; set; }
    }
}
