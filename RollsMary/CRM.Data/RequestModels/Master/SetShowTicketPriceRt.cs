using CRM.Data.DataContext.MasterDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetShowTicketPriceRt : BaseRt {
        [DataMember]
        public List<SetShowTicketPriceResult> pLst { get; set; }
    }
}