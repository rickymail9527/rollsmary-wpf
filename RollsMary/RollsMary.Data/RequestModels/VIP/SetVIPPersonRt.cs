using RollsMary.Data.DataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class SetVIPPersonRt : BaseRt {
        [DataMember]
        public List<GetVIPPersonResult> pVIPPersonLst { get; set; }
    }
}
