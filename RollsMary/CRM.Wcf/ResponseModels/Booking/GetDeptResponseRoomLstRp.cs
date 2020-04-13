using System;
using System.Collections.Generic;
using System.Runtime.Serialization;
using System.Xml.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    [Serializable]
    public class GetDeptResponseRoomLstRp : BaseRp {
        [DataMember]
        [XmlArray("DataSet"), XmlArrayItem("Record")]
        public List<GetDeptResponseRoomLstResult> wLst { get; set; }
    }

    [DataContract]
    [Serializable]
    public class GetDeptResponseRoomLstResult {
        [DataMember]
        [XmlAttribute]
        public long RowID { get; set; }

        [DataMember]
        [XmlAttribute]
        public long wDeptReqRoomRid { get; set; }

        [DataMember]
        [XmlAttribute]
        public long wHotelRid { get; set; }

        [DataMember]
        [XmlAttribute]
        public long wRoomRid { get; set; }

        [DataMember]
        [XmlAttribute]
        public long wBookingRid { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wBigBedQty { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wTwinBedQty { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wSuiteRoom1Qty { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wSuiteRoom2Qty { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wSuiteRoom3Qty { get; set; }

        [DataMember]
        [XmlAttribute]
        public int wDayOfStay { get; set; }

        [DataMember]
        [XmlAttribute]
        public DateTime wStartDate { get; set; }

        [DataMember]
        [XmlAttribute]
        public DateTime wEndDate { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wStatus { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wRepStatus { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wRemark { get; set; }

        [DataMember]
        [XmlAttribute]
        public decimal wTotalAmount { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wIsApproved { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wDeptStatus { get; set; }

        [DataMember]
        [XmlAttribute]
        public DateTime wCrtDt { get; set; }

        [DataMember]
        [XmlAttribute]
        public long wCrtBy { get; set; }

        [DataMember]
        [XmlAttribute]
        public DateTime wUpdDt { get; set; }

        [DataMember]
        [XmlAttribute]
        public long wUpdBy { get; set; }

        [DataMember]
        [XmlAttribute]
        public Guid wGUID { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wIsExtRoom { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wHotelRefNo { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wHotelName { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wRoomName { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wRegionCd { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wEventType { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wIsBilled { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wBookingStatus { get; set; }

        [DataMember]
        [XmlArray("CheckInLst"), XmlArrayItem("CheckIn")]
        public List<CheckInResult> wCheckInLst { get; set; }
    }

    [DataContract]
    [Serializable]
    public class CheckInResult {
        [DataMember]
        [XmlAttribute]
        public DateTime wBookDate { get; set; }

        [DataMember]
        [XmlAttribute]
        public string wCurrCode { get; set; }

        [DataMember]
        [XmlAttribute]
        public decimal wCost { get; set; }

        [DataMember]
        [XmlAttribute]
        public decimal wPrice { get; set; }

        [DataMember]
        [XmlAttribute]
        public decimal wBreakfastPrice { get; set; }

        [DataMember]
        [XmlAttribute]
        public decimal wExtraBedPrice { get; set; }
    }
}