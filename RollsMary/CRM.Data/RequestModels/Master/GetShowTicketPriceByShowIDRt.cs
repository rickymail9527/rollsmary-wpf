using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {

    [DataContract]
    public class GetShowTicketPriceByShowIDRt : BaseListRt {
        [DataMember]
        public long pWShowID { get; set; }
        [DataMember]
        public string pwLangcd { get; set; }
    }
}
