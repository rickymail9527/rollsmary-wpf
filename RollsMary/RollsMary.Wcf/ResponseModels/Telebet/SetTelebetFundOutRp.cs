using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {

    [DataContract]
    public class SetTelebetFundOutRp : BaseListRp {

        [DataMember]
        public List<SetTelebetFundOutResult> wLst { get; set; }

        [DataMember]
        public string wGUID { get; set; }


    }
}