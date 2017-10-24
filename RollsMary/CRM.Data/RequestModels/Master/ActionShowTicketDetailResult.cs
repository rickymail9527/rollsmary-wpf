using CRM.Data.DataContext.MasterDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class ActionShowTicketDetailResult : BaseRt {
        [DataMember]
        public SetShowDetailsResult pSetShowDetailsResult { get; set; }

        [DataMember]
        public List<SetShowTicketPriceResult> pSetShowTicketPriceResult { get; set; }

    }
}