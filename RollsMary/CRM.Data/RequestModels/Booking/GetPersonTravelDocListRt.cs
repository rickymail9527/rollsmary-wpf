using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPersonTravelDocListRt : BaseRt {
        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public long? pPersonRid { get; set; }

        [DataMember]
        public long? pPassengerRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
