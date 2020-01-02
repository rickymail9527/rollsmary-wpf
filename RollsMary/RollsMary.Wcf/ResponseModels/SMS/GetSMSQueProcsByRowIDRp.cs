using RollsMary.Data.DataContext.SMSContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.SMS {

    [DataContract]
    public class GetSMSQueProcsByRowIDRp : BaseSMSRp {

        [DataMember]
        public GetSMSQueProcsByRowIDResult wResult { get; set; }
    }
}