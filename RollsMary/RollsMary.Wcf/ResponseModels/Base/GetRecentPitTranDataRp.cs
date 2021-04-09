using RollsMary.Data.DataContext.SUNERP.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetRecentPitTranDataRp : BaseListRp {

        [DataMember]
        public List<GetRecentPitTranDataResult> wLst { get; set; }
    }
}