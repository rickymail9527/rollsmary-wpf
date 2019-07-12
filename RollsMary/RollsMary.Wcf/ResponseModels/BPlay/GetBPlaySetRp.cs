using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {

    [DataContract]
    public class GetBPlaySetRp : BaseListRp {

        [DataMember]
        public List<GetBPlaySetResult> wLst { get; set; }
    }
}