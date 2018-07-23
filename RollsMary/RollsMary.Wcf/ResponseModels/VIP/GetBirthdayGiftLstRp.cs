using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class GetBirthdayGiftLstRp : BaseRp {
        [DataMember]
        public List<GetBirthdayGiftLstResult> wLst { get; set; }
    }
}