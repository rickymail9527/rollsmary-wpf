using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {

    [DataContract]
    public class GetIOUTran_BPlayRp : BaseListRp {

        [DataMember]
        public List<GetIOUTran_BPlayResult> wLst { get; set; }
    }
}