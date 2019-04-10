using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetmLookUpListRp : BaseListRp {

        [DataMember]
        public List<GetmLookUpResult> wLst { get; set; }
    }
}