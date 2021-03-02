using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetSMSHistoryBySMSTypeRp : BaseListRp {

        [DataMember]
        public List<GetSMSHistoryBySMSTypeResult> wLst { get; set; }
    }
}