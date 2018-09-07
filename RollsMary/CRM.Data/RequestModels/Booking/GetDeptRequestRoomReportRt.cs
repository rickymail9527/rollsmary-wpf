using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRequestRoomReportRt : BaseRt {
        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pRptName { get; set; }

        [DataMember]
        public string pCompanyName { get; set; }

        [DataMember]
        public string pXMLFilter { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
