
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.SMS {

    [DataContract]
    public class SetTransferSMSRp : BaseSMSRp {

        [DataMember]
        public List<Share.Models.SMS.SMSResultModel> wData { get; set; }
    }
}