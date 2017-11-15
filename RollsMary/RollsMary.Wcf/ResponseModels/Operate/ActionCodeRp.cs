using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Operate {

    [DataContract]
    public class ActionCodeRp : BaseRp {

        [DataMember]
        public string NewActionCode { get; set; }

        [DataMember]
        public long RowID { get; set; }
    }
}