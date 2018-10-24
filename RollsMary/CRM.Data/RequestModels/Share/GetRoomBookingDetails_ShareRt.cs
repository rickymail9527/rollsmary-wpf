using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetRoomBookingDetails_ShareRt : BaseListRt {
        [DataMember]
        public string pOrderNo { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public long? pDebitCounterRid { get; set; }

        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public string pRequestAgentCodeIn { get; set; }

        [DataMember]
        public string pRequestDeptCd { get; set; }

        [DataMember]
        public string pFollowUpDeptCd { get; set; }

        [DataMember]
        public string pBookerTel { get; set; }

        [DataMember]
        public long? pRoomRid { get; set; }

        [DataMember]
        public string pRoomSerialNo { get; set; }

        [DataMember]
        public string pReceiptNo { get; set; }

        [DataMember]
        public string pConfirmNo { get; set; }

        [DataMember]
        public string pRoomNo { get; set; }

        [DataMember]
        public string pGetKeyMethod { get; set; }

        [DataMember]
        public char? pHasClientGetKey { get; set; }

        [DataMember]
        public string pGetKeyPasscode { get; set; }

        [DataMember]
        public DateTime? pCheckInDate { get; set; }

        [DataMember]
        public string pNote { get; set; }

        [DataMember]
        public long? pHotelBookingRID { get; set; }

        [DataMember]
        public long? pRoomBookingRID { get; set; }

        [DataMember]
        public long? pTravelPkgRid { get; set; }

        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }
    }
}