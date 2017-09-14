using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetUpdateFerryHelicopterTicketsCostRt : BaseListRt {
        [DataMember]
        public string pVehicleType { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pTicType { get; set; }

        [DataMember]
        public string pFerryClass { get; set; }


    }
}
