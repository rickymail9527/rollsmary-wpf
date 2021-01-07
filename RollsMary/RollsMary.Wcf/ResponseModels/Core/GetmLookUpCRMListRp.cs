using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetmLookUpCRMListRp : BaseListRp {

        [DataMember]
        public List<GetmLookUp_CRMResult> wLst { get; set; }
    }
}