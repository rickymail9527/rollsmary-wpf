using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class GetBirthdayLstRp : BaseRp {
        [DataMember]
        public List<GetBirthdayLstResult> wLst { get; set; }
    }
}