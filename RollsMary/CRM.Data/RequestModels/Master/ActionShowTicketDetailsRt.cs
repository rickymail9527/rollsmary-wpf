using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class ActionShowTicketDetailsRt : BaseRt {
        [DataMember]
        public ActionShowTicketDetailsSubRt pResult { get; set; }
    }
}