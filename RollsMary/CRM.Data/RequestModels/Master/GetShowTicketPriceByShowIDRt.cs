using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetShowTicketPriceByShowIDRt : BaseRt {
        [DataMember]
        public long pShowID { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
