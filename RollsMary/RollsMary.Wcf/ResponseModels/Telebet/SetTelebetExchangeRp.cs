using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class SetTelebetExchangeRp : BaseListRp {
        [DataMember]
        public List<SetTelebetExchangeResult> wLst { get; set; }

        [DataMember]
        public string wGuid { get; set; }
    }
}