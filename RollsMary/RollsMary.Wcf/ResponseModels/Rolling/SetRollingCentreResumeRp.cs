using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class SetRollingCentreResumeRp : BaseListRp {

        [DataMember]
        public List<SetRollingCentreResumeResult> wLst { get; set; }


    }
}