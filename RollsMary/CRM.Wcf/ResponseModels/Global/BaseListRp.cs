using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels {

    [DataContract]
    public abstract class BaseListRp : BaseRp {

        [DataMember]
        public int? wRecordCount { get; set; }
    }
}