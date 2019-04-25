using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.SMS {

    [DataContract]
    public abstract class BaseSMSListRp : BaseSMSRp {

        [DataMember]
        public int? wRecordCount { get; set; }
    }
}