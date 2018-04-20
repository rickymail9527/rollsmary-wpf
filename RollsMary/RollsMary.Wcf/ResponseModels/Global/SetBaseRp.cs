using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels {
    [DataContract]
    public class SetBaseRp : BaseRp {

        [DataMember]
        public long ReturnRowID { get; set; }

        [DataMember]
        public List<long> ReturnRowIDList { get; set; }
    }
}