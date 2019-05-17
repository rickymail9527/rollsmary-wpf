using System.Runtime.Serialization;
using System.Data;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetDataTableRp_Base : BaseRp {

        [DataMember]
        public DataTable wData { get; set; }
    }
}