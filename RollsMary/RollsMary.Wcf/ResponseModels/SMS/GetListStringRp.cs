
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.SMS {

    [DataContract]
    public class GetListStringRp : BaseSMSRp {

        [DataMember]
        public List<string> wData { get; set; }
    }
}