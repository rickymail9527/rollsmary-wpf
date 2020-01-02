using RollsMary.Data.DataContext.SMSContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.SMS {

    [DataContract]
    public class GetManualPendingSMSListRp : BaseSMSRp {
        [DataMember]
        public List<GetManualPendingSMSListResult> wLst { get; set; }
    }
}