using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {

    [DataContract]
    public class GetCapitalTran_BPlayRp : BaseListRp {

        [DataMember]
        public List<GetCapitalTran_BPlayResult> wLst { get; set; }
    }
}