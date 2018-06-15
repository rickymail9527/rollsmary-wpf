using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomBookingLstRt : BaseListRt {
        [DataMember]
        public string pOrderNo { get; set; }

        [DataMember]
        public DateTime? pFromDt { get; set; }

        [DataMember]
        public DateTime? pToDt { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pDebitCounterRidXML { get; set; }

        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public string pDebitAgentCodeIn { get; set; }

        [DataMember]
        public string pReqAgentCodeIn { get; set; }

        [DataMember]
        public string pReqDeptCode { get; set; }

        [DataMember]
        public string pFollowUpDeptCode { get; set; }

        [DataMember]
        public string pAssBookerTel { get; set; }

        [DataMember]
        public long? pRoomRid { get; set; }

        [DataMember]
        public string pRoomNo { get; set; }

        [DataMember]
        public string pGetKeyMethod { get; set; }

        [DataMember]
        public char? pHasClientGetKey { get; set; }

        [DataMember]
        public string pGetKeyPasscode { get; set; }

        [DataMember]
        public DateTime? pCheckOutDt { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public long? pCounterRid { get; set; }

        [DataMember]
        public string pConfirmationNo { get; set; }

        [DataMember]
        public char? pHasStaffGetKey { get; set; }

        [DataMember]
        public char? pIsExtension { get; set; }

        [DataMember]
        public char? pIsConsigned { get; set; }

        [DataMember]
        public char? pCallCustomer { get; set; }

        [DataMember]
        public char? pQuickCollectKey { get; set; }

        [DataMember]
        public char? pIsCleaning { get; set; }

        [DataMember]
        public char? pNoteRemark { get; set; }

        [DataMember]
        public char? pWarmReminderSMS { get; set; }

        [DataMember]
        public char? pIsConnectedRoom { get; set; }

        [DataMember]
        public char? pRoomSMSSent { get; set; }

        [DataMember]
        public char? pSameFloor { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pBookingStatusXML { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public long? pTravelPkgRid { get; set; }
        [DataMember]
        public long? pRoomBookingRID { get; set; }
        [DataMember]
        public string pFromDate { get; set; }
        [DataMember]
        public string pToDate { get; set; }
        [DataMember]
        public string pCheckOutDate { get; set; }
    }
}