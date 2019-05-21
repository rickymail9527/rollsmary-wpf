using RollsMary.Data.DataContext.SMSContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {
    public class SetSMSRecoveryRt : BaseListRt {
        [DataMember]
        public List<GetSMSRecoveryResult> pData { get; set; }
    }
}
