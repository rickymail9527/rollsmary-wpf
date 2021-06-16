using RollsMary.Data.DataContext.Rolling_SUNERPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class GetPitRequestListRp : BaseListRp {

        [DataMember]
        public List<GetPitRequestListResult> wLst { get; set; }
    }
}