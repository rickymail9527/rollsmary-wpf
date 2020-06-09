using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetTicketCollectionPointLstRt : BaseListRt {
        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pBookingType { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }

}
