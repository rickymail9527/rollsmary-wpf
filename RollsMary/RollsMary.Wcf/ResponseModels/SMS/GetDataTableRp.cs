using System.Runtime.Serialization;
using System.Data;

namespace RollsMary.Wcf.ResponseModels.SMS {

    [DataContract]
    public class GetDataTableRp : BaseSMSRp {

        [DataMember]
        public DataTable wData { get; set; }
    }
}