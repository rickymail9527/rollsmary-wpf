using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetTicketCollectionPoint_ShareRt : BaseListRt
    {
       
        [DataMember]
        public string pwCode { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string @pBookingType { get; set; }
    }

}
