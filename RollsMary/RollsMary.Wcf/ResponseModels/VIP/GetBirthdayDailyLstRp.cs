using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class GetBirthdayDailyLstRp : BaseRp {
        [DataMember]
        public List<GetBirthdayDailyLstResult> wLst { get; set; }
    }
}