using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class ActionHeliPassengerInfoResult : BaseRt {

        [DataMember]
        public string wAccount { get; set; }

        [DataMember]
        public string wRoute { get; set; }

        [DataMember]
        public string wHeliBookingNo { get; set; }

        [DataMember]
        public string wTravelDocTypeName { get; set; }
        
        [DataMember]
        public string wBookingNo { get; set; }

        [DataMember]
        public string wRoleName { get; set; }
        
        [DataMember]
        public string wEnglishNamePinyin { get; set; }

        [DataMember]
        public string wRefNo { get; set; }

        [DataMember]
        public int wSeqNo { get; set; }

        [DataMember]
        public SetPersonInfoResult pPersonInfoResult { get; set; }

        [DataMember]
        public SetPersonTravelDocInfoResult pPersonTravelDocInfoResult { get; set; }

        [DataMember]
        public SetPassengerDetailsResult pPassengerDetailsResult { get; set; }

    }
}
