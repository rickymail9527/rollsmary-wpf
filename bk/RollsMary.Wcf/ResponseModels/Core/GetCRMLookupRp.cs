using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetCRMLookUpRp : BaseRp {

        [DataMember]
        public List<GetCRMLookUpResult> wLst { get; set; }
    }
}