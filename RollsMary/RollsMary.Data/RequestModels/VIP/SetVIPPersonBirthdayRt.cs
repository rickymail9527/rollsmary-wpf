using RollsMary.Data.DataContext.VIPContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class SetVIPPersonBirthdayRt : BaseRt {
        [DataMember]
        public List<SetVIPPersonBirthdayResult> pVIPPersonLst { get; set; }
    }
}
