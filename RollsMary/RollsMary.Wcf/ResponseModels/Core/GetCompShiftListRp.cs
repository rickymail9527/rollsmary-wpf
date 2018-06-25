using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetCompShiftListRp : BaseRp {

        [DataMember]
        public List<GetCompShiftResult> wLst { get; set; }
    }
}