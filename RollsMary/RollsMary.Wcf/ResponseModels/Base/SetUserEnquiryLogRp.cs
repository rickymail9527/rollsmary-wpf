using RollsMary.Data.DataContext.BaseContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class SetUserEnquiryLogRp : BaseListRp {

        [DataMember]
        public List<SetUserEnquiryLogResult> wLst { get; set; }
    }
}